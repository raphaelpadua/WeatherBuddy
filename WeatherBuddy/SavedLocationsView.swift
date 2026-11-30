import SwiftUI

// Saved tab: every saved city with its current weather. Swipe to delete, tap to add.
struct SavedLocationsView: View {
    // @Binding: this screen edits the list owned by ContentView, so the other tabs see changes.
    @Binding var locations: [SavedLocation]
    @AppStorage("temperatureUnit") private var temperatureUnit: TemperatureUnit = .fahrenheit
    // Weather for each city, looked up by the city's id.
    @State private var weather: [UUID: LocationWeather] = [:]
    @State private var showingSettings = false
    @State private var showingAddLocation = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(locations) { location in
                        LocationRow(location: location, weather: weather[location.id])
                            .swipeActions(edge: .leading){
                                Button("Star", systemImage: "star.fill"){
                                    starLocation(locToStar: location)
                                    saveLocations(locations)
                                }.tint(Color.star)
                        }
                            
                    }
                    .onDelete { offsets in
                        locations.remove(atOffsets: offsets)
                    }
                } header: {
                    Text(locations.count == 1 ? "1 place" : "\(locations.count) places")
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
            // A city was added or deleted: save the list and refresh.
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
    private func starLocation(locToStar: SavedLocation){
        var locationIndex: Int = -1
        for i in 0..<locations.count {
            if (locations[i].id == locToStar.id){
                locationIndex = i
            }
        }
        if(locationIndex >= 0) {
            for i in 0..<locations.count{
                locations[i].starred = false
            }
            locations[locationIndex].starred = true
        } else {
            print("star location not found.")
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
            Image(systemName:location.starred ? "star.fill" : "star").foregroundStyle(Color.yellow)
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

    // "Cloudy", or "Cloudy · 10:11 PM" when the city is in a different time zone.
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

#Preview {
    @Previewable @State var previewLocations = SavedLocation.startingLocations
    SavedLocationsView(locations: $previewLocations)
}
