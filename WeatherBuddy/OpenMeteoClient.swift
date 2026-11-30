import Foundation

// All network calls live here. Open-Meteo is free and needs no API key.
// Each screen asks only for the fields it shows.
enum OpenMeteo {

    // Saved Locations: one small request per city.
    static func weather(for location: SavedLocation) async throws -> LocationWeather {
        let r: RowResponse = try await forecast(for: location, "&current=temperature_2m,weather_code"
            + "&daily=temperature_2m_max,temperature_2m_min&forecast_days=1")
        return LocationWeather(temperature: r.current.temperature_2m,
                               high: r.daily.temperature_2m_max[0],
                               low: r.daily.temperature_2m_min[0],
                               code: r.current.weather_code,
                               utcOffsetSeconds: r.utc_offset_seconds)
    }

    // Today: current conditions, the next 24 hours, and today's extras (UV, wind, rain).
    static func todayWeather(for location: SavedLocation) async throws -> TodayWeather {
        let r: TodayResponse = try await forecast(for: location, "&current=temperature_2m,weather_code,relative_humidity_2m"
            + "&hourly=temperature_2m,weather_code"
            + "&daily=temperature_2m_max,temperature_2m_min,uv_index_max,wind_speed_10m_max,precipitation_probability_max"
            + "&forecast_days=1&forecast_hours=24") // hourly starts at the current hour
        return TodayWeather(temperature: r.current.temperature_2m,
                            humidity: r.current.relative_humidity_2m,
                            code: r.current.weather_code,
                            high: r.daily.temperature_2m_max[0],
                            low: r.daily.temperature_2m_min[0],
                            rainChance: r.daily.precipitation_probability_max[0] ?? 0,
                            uvIndex: r.daily.uv_index_max[0],
                            windMax: r.daily.wind_speed_10m_max[0],
                            hours: r.hourly.time.indices.map { i in
                                HourWeather(time: r.hourly.time[i],
                                            temperature: r.hourly.temperature_2m[i],
                                            code: r.hourly.weather_code[i])
                            })
    }

    // Forecast: 7 days. The API returns parallel arrays (one per field),
    // so we zip them by index into one ForecastDay per day.
    static func weekForecast(for location: SavedLocation) async throws -> [ForecastDay] {
        let r: WeekResponse = try await forecast(for: location,
            "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&forecast_days=7")
        return r.daily.time.indices.map { i in
            ForecastDay(date: r.daily.time[i],
                        code: r.daily.weather_code[i],
                        rainChance: r.daily.precipitation_probability_max[i] ?? 0,
                        low: Int(r.daily.temperature_2m_min[i].rounded()),
                        high: Int(r.daily.temperature_2m_max[i].rounded()))
        }
    }

    // Add Location: turns a city name into matches with coordinates (geocoding).
    static func searchCities(_ name: String) async throws -> [SavedLocation] {
        var components = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")!
        components.queryItems = [URLQueryItem(name: "name", value: name)]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let response = try JSONDecoder().decode(SearchResponse.self, from: data)
        return (response.results ?? []).map { city in
            SavedLocation(name: city.name,
                          region: [city.admin1, city.country].compactMap { $0 }.joined(separator: ", "),
                          latitude: city.latitude,
                          longitude: city.longitude,
                          starred: false)
        }
    }

    // Shared by the three forecast calls: builds the URL with the units from Settings,
    // downloads with async/await, and decodes the JSON into whatever type T the caller wants.
    private static func forecast<T: Decodable>(for location: SavedLocation, _ fields: String) async throws -> T {
        let tempUnit = UserDefaults.standard.string(forKey: "temperatureUnit") ?? "fahrenheit"
        let windUnit = UserDefaults.standard.string(forKey: "windSpeedUnit") ?? "mph"
        let url = URL(string: "https://api.open-meteo.com/v1/forecast"
            + "?latitude=\(location.latitude)&longitude=\(location.longitude)"
            + "&temperature_unit=\(tempUnit)&wind_speed_unit=\(windUnit)&timezone=auto"
            + fields)!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(T.self, from: data)
    }
}

// These mirror the JSON Open-Meteo sends back. The property names match the JSON keys
// exactly (snake_case), so Swift's Decodable can fill them in with no extra code.
private struct RowResponse: Decodable {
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

private struct TodayResponse: Decodable {
    struct Current: Decodable {
        var temperature_2m: Double
        var weather_code: Int
        var relative_humidity_2m: Int
    }
    struct Hourly: Decodable {
        var time: [String]
        var temperature_2m: [Double]
        var weather_code: [Int]
    }
    struct Daily: Decodable {
        var temperature_2m_max: [Double]
        var temperature_2m_min: [Double]
        var uv_index_max: [Double]
        var wind_speed_10m_max: [Double]
        var precipitation_probability_max: [Int?]
    }
    var current: Current
    var hourly: Hourly
    var daily: Daily
}

private struct WeekResponse: Decodable {
    struct Daily: Decodable {
        var time: [String]
        var weather_code: [Int]
        var temperature_2m_max: [Double]
        var temperature_2m_min: [Double]
        var precipitation_probability_max: [Int?]
    }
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
