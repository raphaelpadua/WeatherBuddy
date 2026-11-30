import SwiftUI

// The root of the app: three tabs that share the same data.
struct ContentView: View {
    // The saved cities live here so Today, Forecast and Saved all see the same list.
    @State private var locations = loadLocations()
    @StateObject private var finder = LocationFinder()
    // @AppStorage reads and writes UserDefaults, so Settings changes show up everywhere.
    @AppStorage("useCurrentLocation") private var useCurrentLocation = false
    
    // Which city Today and Forecast show: your GPS location if that setting is on,
    // otherwise the starred city (or the first one if none is starred).
    private var location: SavedLocation {
        if useCurrentLocation, let here = finder.location { return here }
        return locations.first { $0.starred } ?? locations.first ?? SavedLocation.startingLocations[0]
    }
    
    var body: some View {
        TabView {
            TodayView(location: location, refreshLocation: refreshLocation)
                .tabItem { Label("Today", systemImage: "sun.max.fill") }

            ForecastView(location: location, refreshLocation: refreshLocation)
                .tabItem { Label("Forecast", systemImage: "calendar") }
                    
            SavedLocationsView(locations: $locations)
                .tabItem { Label("Saved", systemImage: "star.fill") }
                
        }
        // Runs on launch and again whenever the setting is toggled.
        .task(id: useCurrentLocation) {
            if useCurrentLocation { finder.start() }
        }
    }

    // Pull-to-refresh on Today and Forecast calls this to look up the location again.
    private func refreshLocation() {
        if useCurrentLocation { finder.start() }
    }
}

#Preview {
    ContentView()
}
