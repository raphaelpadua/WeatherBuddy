import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.max.fill") }
            SavedLocationsView()
                .tabItem { Label("Saved", systemImage: "star.fill") }
        }
    }
}

#Preview {
    ContentView()
}
