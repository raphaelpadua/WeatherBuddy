import SwiftUI
import UserNotifications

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
            .onChange(of: weatherAlerts) { _, isOn in
                guard isOn else { return }
                Task {
                    let granted = (try? await UNUserNotificationCenter.current()
                        .requestAuthorization(options: [.alert, .sound])) ?? false
                    if !granted { weatherAlerts = false }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}