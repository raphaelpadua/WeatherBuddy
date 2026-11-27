import SwiftUI

/// A city the user has saved
struct SavedLocation: Codable, Identifiable {
    var id = UUID()
    var name: String
    var region: String
    var latitude: Double
    var longitude: Double
}

/// The weather we show for one city.
struct LocationWeather {
    var temperature: Double
    var high: Double
    var low: Double
    var code: Int
    var utcOffsetSeconds: Int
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
