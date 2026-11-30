import SwiftUI

/// A city the user has saved
struct SavedLocation: Codable, Identifiable {
    var id = UUID()
    var name: String
    var region: String
    var latitude: Double
    var longitude: Double
    var starred: Bool
    
    static let startingStarredLocation = SavedLocation(name: "San Francisco", region: "California, United States", latitude: 37.77, longitude: -122.42, starred: true)
    static let startingLocations = [
         SavedLocation(name: "San Francisco", region: "California, United States", latitude: 37.77, longitude: -122.42, starred: true),
         SavedLocation(name: "Fullerton", region: "California, United States", latitude: 33.87, longitude: -117.93,starred: false),
         SavedLocation(name: "Los Angeles", region: "California, United States", latitude: 34.05, longitude: -118.24, starred: false),
         SavedLocation(name: "Seattle", region: "Washington, United States", latitude: 47.61, longitude: -122.33, starred: false),
         SavedLocation(name: "New York", region: "New York, United States", latitude: 40.71, longitude: -74.01, starred: false),
         SavedLocation(name: "Tokyo", region: "Tokyo, Japan", latitude: 35.69, longitude: 139.69, starred: false),
         
    ]
}

/// The weather we show for one city.
struct LocationWeather {
    var temperature: Double
    var high: Double
    var low: Double
    var code: Int
    var utcOffsetSeconds: Int
}


struct DetailedWeather {
        let currentTime: String
        let currentTemperature: Float
        let currentRelativeHumidity: Float
        let currentCode: Float
    
        let hourlyTime: [String]
        let hourlyTemperature: [Float]
        let hourlyWeatherCode: [Float]
        let hourlyInfo: [(String, Float, Float)]
    
        let dailyTime: [String]
        let dailyTemperatureMax: [Float]
        let dailyTemperatureMin: [Float]
        let dailyUVIndexMax: [Float]
        let dailyWindSpeedMax: [Float]
        let dailyPrecipitationProbabilityMax: [Float]
    
    static func emptyDetailedWeather() -> DetailedWeather{
        return DetailedWeather(
            currentTime: "",
            currentTemperature: 0,
            currentRelativeHumidity: 0,
            currentCode: 0,
            hourlyTime: [""],
            hourlyTemperature: [0],
            hourlyWeatherCode: [0],
            hourlyInfo: [("", 0, 0)],
            dailyTime: [""],
            dailyTemperatureMax: [0],
            dailyTemperatureMin: [0],
            dailyUVIndexMax: [0],
            dailyWindSpeedMax: [0],
            dailyPrecipitationProbabilityMax: [0]
        )
    }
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
