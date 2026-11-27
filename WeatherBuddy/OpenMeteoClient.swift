import Foundation

/// Calls the free Open-Meteo APIs (no API key needed).
enum OpenMeteo {

    /// Current temperature, today's high/low and weather code for one city.
    static func weather(for location: SavedLocation) async throws -> LocationWeather {
        let url = URL(string: "https://api.open-meteo.com/v1/forecast"
            + "?latitude=\(location.latitude)&longitude=\(location.longitude)"
            + "&current=temperature_2m,weather_code"
            + "&daily=temperature_2m_max,temperature_2m_min"
            + "&temperature_unit=fahrenheit"
            + "&timezone=auto&forecast_days=1")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(ForecastResponse.self, from: data)
        return LocationWeather(
            temperature: response.current.temperature_2m,
            high: response.daily.temperature_2m_max[0],
            low: response.daily.temperature_2m_min[0],
            code: response.current.weather_code,
            utcOffsetSeconds: response.utc_offset_seconds
        )
    }

    /// Finds cities matching a name, for the Add location screen.
    static func searchCities(_ name: String) async throws -> [SavedLocation] {
        var components = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")!
        components.queryItems = [URLQueryItem(name: "name", value: name)]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let response = try JSONDecoder().decode(SearchResponse.self, from: data)
        return (response.results ?? []).map { city in
            SavedLocation(name: city.name,
                          region: [city.admin1, city.country].compactMap { $0 }.joined(separator: ", "),
                          latitude: city.latitude,
                          longitude: city.longitude)
        }
    }
}

// The JSON shapes Open-Meteo sends back. Property names match the JSON keys.

private struct ForecastResponse: Decodable {
    struct Current: Decodable {
        var temperature_2m: Double
        var weather_code: Int
    }
    struct Daily: Decodable {
        var temperature_2m_max: [Double]
        var temperature_2m_min: [Double]
    }
    var utc_offset_seconds: Int
    var current: Current
    var daily: Daily
}

private struct SearchResponse: Decodable {
    struct City: Decodable {
        var name: String
        var latitude: Double
        var longitude: Double
        var country: String?
        var admin1: String?
    }
    var results: [City]?
}
