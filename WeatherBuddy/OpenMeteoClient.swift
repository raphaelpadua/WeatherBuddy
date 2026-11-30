import Foundation

/// Calls the free Open-Meteo APIs (no API key needed).
enum OpenMeteo {

    /// Current temperature, today's high/low and weather code for one city.
    static func weather(for location: SavedLocation) async throws -> LocationWeather {
        let tempUnit = UserDefaults.standard.string(forKey: "temperatureUnit") ?? "fahrenheit"
        let url = URL(string: "https://api.open-meteo.com/v1/forecast"
            + "?latitude=\(location.latitude)&longitude=\(location.longitude)"
            + "&current=temperature_2m,weather_code"
            + "&daily=temperature_2m_max,temperature_2m_min"
            + "&temperature_unit=\(tempUnit)"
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
    
    static func detailedWeather(for location: SavedLocation) async throws -> DetailedWeather {
        let tempUnit = UserDefaults.standard.string(forKey: "temperatureUnit") ?? "fahrenheit"
        let windUnit = UserDefaults.standard.string(forKey: "windSpeedUnit") ?? "mph"
        let url = URL(string: "https://api.open-meteo.com/v1/forecast"
            + "?latitude=\(location.latitude)&longitude=\(location.longitude)"
            + "&daily=temperature_2m_max,temperature_2m_min,uv_index_max,wind_speed_10m_max,precipitation_probability_max"
            + "&hourly=temperature_2m,weather_code"
             + "&current=weather_code,temperature_2m,relative_humidity_2m"
            + "&timezone=auto&forecast_days=1&temperature_unit=\(tempUnit)&wind_speed_unit=\(windUnit)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        //if let jsonResponse = String(data: data, encoding: .utf8){
        //    print(jsonResponse)
        //}
        let response = try JSONDecoder().decode(DetailedWeatherData.self, from: data)
        return DetailedWeather(
             currentTime: response.current.time,
             currentTemperature: response.current.temperature_2m,
             currentRelativeHumidity: response.current.relative_humidity_2m,
             currentCode: response.current.weather_code,
             hourlyTime: response.hourly.time,
             hourlyTemperature: response.hourly.temperature_2m,
             hourlyWeatherCode: response.hourly.weather_code,
             hourlyInfo: combineTimeTempAndWeatherCode(time: response.hourly.time, temp: response.hourly.temperature_2m, code: response.hourly.weather_code),
             dailyTime: response.daily.time,
             dailyTemperatureMax: response.daily.temperature_2m_max,
             dailyTemperatureMin: response.daily.temperature_2m_min,
             dailyUVIndexMax: response.daily.uv_index_max,
             dailyWindSpeedMax: response.daily.wind_speed_10m_max,
             dailyPrecipitationProbabilityMax: response.daily.precipitation_probability_max
         )
    }
    
    static func combineTimeTempAndWeatherCode(time: [String], temp: [Float], code: [Float]) -> [(String, Float, Float)]{
        var returnArray: [(String, Float, Float)] = []
        for i in 0..<time.count{
            returnArray.append((time[i], temp[i], code[i]))
        }
        return returnArray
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
                          longitude: city.longitude,
                          starred: false)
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

struct DetailedWeatherData: Decodable {
    
    struct Current: Decodable {
        let time: String
        let temperature_2m: Float
        let weather_code: Float
        let relative_humidity_2m: Float
    }
     
    struct Hourly: Decodable {
        let time: [String]
        let temperature_2m: [Float]
        let weather_code: [Float]
    }
    struct Daily: Decodable {
        let time: [String]
        let temperature_2m_max: [Float]
        let temperature_2m_min: [Float]
        let uv_index_max: [Float]
        let wind_speed_10m_max: [Float]
        let precipitation_probability_max: [Float]
    }
    let current: Current
    let hourly: Hourly
    let daily: Daily

    
}