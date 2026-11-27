import SwiftUI

struct SavedLocationsView: View {
    @State private var locations: [SavedLocation] = loadLocations()
    @State private var weather: [UUID: LocationWeather] = [:]
    @State private var showingSettings = false
    @State private var showingAddLocation = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(locations) { location in
                        LocationRow(location: location, weather: weather[location.id])
                    }
                    .onDelete { offsets in
                        locations.remove(atOffsets: offsets)
                    }
                } header: {
                    Text("\(locations.count) places")
                        .textCase(nil)
                }

                Section {
                    Button("Add location", systemImage: "plus") {
                        showingAddLocation = true
                    }
                }
            }
            .navigationTitle("Saved Locations")
            .toolbar {
                Button("Settings", systemImage: "gearshape") {
                    showingSettings = true
                }
            }
            .task { await loadWeather() }
            .refreshable { await loadWeather() }
            .onChange(of: locations.count) {
                saveLocations(locations)
                Task { await loadWeather() }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingAddLocation) {
                AddLocationView { newLocation in
                    locations.append(newLocation)
                }
            }
        }
    }

    func loadWeather() async {
        for location in locations {
            weather[location.id] = try? await OpenMeteo.weather(for: location)
        }
    }
}

struct LocationRow: View {
    let location: SavedLocation
    let weather: LocationWeather?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(location.name)
                    .font(.body.weight(.semibold))
                Text(detailText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if let weather {
                Image(systemName: weatherSymbol(for: weather.code))
                    .font(.title2)
                    .foregroundStyle(weather.code == 0 ? .orange : .secondary)

                VStack(alignment: .trailing) {
                    Text("\(Int(weather.temperature.rounded()))°")
                        .font(.system(size: 28))
                    Text("H \(Int(weather.high.rounded()))°  L \(Int(weather.low.rounded()))°")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(width: 84, alignment: .trailing)
            } else {
                ProgressView()
            }
        }
        .padding(.vertical, 6)
    }

    /// e.g. "Sunny", or "Clear · 4:45 AM" when the city is in another time zone.
    var detailText: String {
        guard let weather else { return "" }
        let label = weatherLabel(for: weather.code)
        if weather.utcOffsetSeconds == TimeZone.current.secondsFromGMT() {
            return label
        }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.timeZone = TimeZone(secondsFromGMT: weather.utcOffsetSeconds)
        return "\(label) · \(formatter.string(from: Date()))"
    }
}

private let storageKey = "savedLocations"

private func loadLocations() -> [SavedLocation] {
    if let data = UserDefaults.standard.data(forKey: storageKey),
       let saved = try? JSONDecoder().decode([SavedLocation].self, from: data) {
        return saved
    }
    // First launch: the cities from the Figma design.
    return [
        SavedLocation(name: "San Francisco", region: "California, United States", latitude: 37.77, longitude: -122.42),
        SavedLocation(name: "Fullerton", region: "California, United States", latitude: 33.87, longitude: -117.93),
        SavedLocation(name: "Los Angeles", region: "California, United States", latitude: 34.05, longitude: -118.24),
        SavedLocation(name: "Seattle", region: "Washington, United States", latitude: 47.61, longitude: -122.33),
        SavedLocation(name: "New York", region: "New York, United States", latitude: 40.71, longitude: -74.01),
        SavedLocation(name: "Tokyo", region: "Tokyo, Japan", latitude: 35.69, longitude: 139.69),
    ]
}

private func saveLocations(_ locations: [SavedLocation]) {
    if let data = try? JSONEncoder().encode(locations) {
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

#Preview {
    SavedLocationsView()
}
