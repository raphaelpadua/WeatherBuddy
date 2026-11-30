import Foundation

/// A city the user has saved.
struct SavedLocation: Codable, Identifiable {
    var id = UUID()
    var name: String
    var region: String
    var latitude: Double
    var longitude: Double
    var starred: Bool

    /// The cities from the Figma design, used on first launch.
    static let startingLocations = [
        SavedLocation(name: "San Francisco", region: "California, United States", latitude: 37.77, longitude: -122.42, starred: true),
        SavedLocation(name: "Fullerton", region: "California, United States", latitude: 33.87, longitude: -117.93, starred: false),
        SavedLocation(name: "Los Angeles", region: "California, United States", latitude: 34.05, longitude: -118.24, starred: false),
        SavedLocation(name: "Seattle", region: "Washington, United States", latitude: 47.61, longitude: -122.33, starred: false),
        SavedLocation(name: "New York", region: "New York, United States", latitude: 40.71, longitude: -74.01, starred: false),
        SavedLocation(name: "Tokyo", region: "Tokyo, Japan", latitude: 35.69, longitude: 139.69, starred: false),
    ]
}

/// The saved cities are kept in UserDefaults as JSON.
func loadLocations() -> [SavedLocation] {
    if let data = UserDefaults.standard.data(forKey: "savedLocations"),
       let saved = try? JSONDecoder().decode([SavedLocation].self, from: data) {
        return saved
    }
    return SavedLocation.startingLocations
}

func saveLocations(_ locations: [SavedLocation]) {
    if let data = try? JSONEncoder().encode(locations) {
        UserDefaults.standard.set(data, forKey: "savedLocations")
    }
}

/// One row on Saved Locations.
struct LocationWeather {
    var temperature: Double
    var high: Double
    var low: Double
    var code: Int
    var utcOffsetSeconds: Int
}

/// The Today screen. Starts at zero until the API answers.
struct TodayWeather {
    var temperature = 0.0
    var humidity = 0
    var code = 0
    var high = 0.0
    var low = 0.0
    var rainChance = 0
    var uvIndex = 0.0
    var windMax = 0.0
    var hours: [HourWeather] = []
}

struct HourWeather: Identifiable {
    var id: String { time }
    let time: String // "2026-11-29T14:00"
    let temperature: Double
    let code: Int
}

/// One day on the Forecast screen.
struct ForecastDay: Identifiable {
    var id: String { date }
    let date: String // "2026-11-29"
    let code: Int
    let rainChance: Int
    let low: Int
    let high: Int
}

/// Turns an Open-Meteo weather code into a label and an SF Symbol.
func weatherLabel(for code: Int) -> String {
    switch code {
    case 0: return "Sunny"
    case 1, 2: return "Partly cloudy"
    case 3: return "Cloudy"
    case 45, 48: return "Fog"
    case 51...67, 80...82: return "Rain"
    case 71...77, 85, 86: return "Snow"
    case 95...99: return "Thunderstorm"
    default: return "Unknown"
    }
}

func weatherSymbol(for code: Int) -> String {
    switch code {
    case 0: return "sun.max"
    case 1, 2, 3: return "cloud"
    case 45, 48: return "cloud.fog"
    case 51...67, 80...82: return "cloud.rain"
    case 71...77, 85, 86: return "cloud.snow"
    case 95...99: return "cloud.bolt.rain"
    default: return "questionmark"
    }
}
