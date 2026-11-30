import SwiftUI

private let storageKey = "savedLocations"
struct ContentView: View {
    @State private var locations: [SavedLocation] = loadLocations()
    @State private var starredLocation: SavedLocation = findStarredLocation()
    
    var body: some View {
    TabView {
        //TodayView()
          //  .tabItem { Label("Today", systemImage: "sun.max.fill") }
        TodayView(locations: $locations, starredLocation: $starredLocation)
         .tabItem { Label("Today", systemImage: "sun.max.fill") }
        //SavedLocationsView()
          //  .tabItem { Label("Saved", systemImage: "star.fill") }
        
         ForecastView()
             .tabItem { Label("Forecast", systemImage: "calendar") }

         SavedLocationsView(locations: $locations)
             .tabItem { Label("Saved", systemImage: "star.fill") }
         
        }
    }
}


 private func loadLocations() -> [SavedLocation] {
     if let data = UserDefaults.standard.data(forKey: storageKey),
        let saved = try? JSONDecoder().decode([SavedLocation].self, from: data) {
         return saved
     }
     // First launch: the cities from the Figma design.
     //staredLocation = SavedLocation.startingLocations[0]
     return SavedLocation.startingLocations
 }
 
private func findStarredLocation() -> SavedLocation {
    if let data = UserDefaults.standard.data(forKey: storageKey),
       let saved = try? JSONDecoder().decode([SavedLocation].self, from: data) {
            for loc in saved {
                if loc.starred == true {
                    return loc
                }
            }
        print("Error, no starred locations. Likely bug. Please fix.")
        //return saved.
    }
    for loc in SavedLocation.startingLocations {
        if loc.starred == true {
            return loc
        }
    }
    print("Error, no starred locations. Likely bug. Please fix.")
    return SavedLocation.startingLocations[0]
}
 

#Preview {
    ContentView()
}
