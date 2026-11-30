import SwiftUI

struct SavedLocationsView: View {
    @Binding var locations: [SavedLocation]
    @AppStorage("temperatureUnit") private var temperatureUnit: TemperatureUnit = .fahrenheit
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
            .onChange(of: temperatureUnit) { Task { await loadWeather() } }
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
    return SavedLocation.startingLocations
}

private func saveLocations(_ locations: [SavedLocation]) {
    if let data = try? JSONEncoder().encode(locations) {
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

#Preview {
    @Previewable @State var previewLocations = SavedLocation.startingLocations
    SavedLocationsView(locations: $previewLocations)
}