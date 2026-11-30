import SwiftUI

// The raw values ("celsius", "kmh", ...) are exactly what the Open-Meteo API expects,
// so a setting can go straight into the request URL.
enum TemperatureUnit: String, CaseIterable, Identifiable {
    case celsius, fahrenheit
    var id: String { rawValue }
    var label: String { self == .celsius ? "°C" : "°F" }
}

enum WindSpeedUnit: String, CaseIterable, Identifiable {
    case mph, kmh, ms, kn
    var id: String { rawValue }
    var label: String {
        switch self {
        case .mph: return "mph"
        case .kmh: return "km/h"
        case .ms: return "m/s"
        case .kn: return "knots"
        }
    }
}

// Settings sheet, opened from the gear on every tab. Each choice is saved with @AppStorage,
// and the screens that read the same key update by themselves.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("temperatureUnit") private var temperatureUnit: TemperatureUnit = .fahrenheit
    @AppStorage("windSpeedUnit") private var windSpeedUnit: WindSpeedUnit = .mph
    @AppStorage("useCurrentLocation") private var useCurrentLocation = false
    @AppStorage("weatherAlerts") private var weatherAlerts = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Units") {
                    Picker("Temperature", selection: $temperatureUnit) {
                        ForEach(TemperatureUnit.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    Picker("Wind speed", selection: $windSpeedUnit) {
                        ForEach(WindSpeedUnit.allCases) { Text($0.label).tag($0) }
                    }
                }

                Section {
                    Toggle("Use current location", isOn: $useCurrentLocation)
                    Toggle("Weather alerts", isOn: $weatherAlerts)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Done") { dismiss() }
            }
        }
    }
}

#Preview {
    SettingsView()
}