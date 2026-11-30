import SwiftUI

struct ContentView: View {
    @State private var locations = loadLocations()
    @StateObject private var finder = LocationFinder()
    @AppStorage("useCurrentLocation") private var useCurrentLocation = false

    /// What Today and Forecast show: your current location when that setting is on
    /// (once it's found), otherwise the starred city.
    private var location: SavedLocation {
        if useCurrentLocation, let here = finder.location { return here }
        return locations.first { $0.starred } ?? locations.first ?? SavedLocation.startingLocations[0]
    }

    var body: some View {
        TabView {
            TodayView(location: location)
                .tabItem { Label("Today", systemImage: "sun.max.fill") }

            ForecastView(location: location)
                .tabItem { Label("Forecast", systemImage: "calendar") }

            SavedLocationsView(locations: $locations)
                .tabItem { Label("Saved", systemImage: "star.fill") }
        }
        .task(id: useCurrentLocation) {
            if useCurrentLocation { finder.start() }
        }
    }
}

#Preview {
    ContentView()
}
