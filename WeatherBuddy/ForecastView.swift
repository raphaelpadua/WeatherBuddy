import SwiftUI

// Forecast tab: the next 7 days, each with a bar showing its low-to-high range.
struct ForecastView: View {
    let location: SavedLocation
    @State private var days: [ForecastDay] = []
    @State private var showingSettings = false
    @AppStorage("temperatureUnit") private var temperatureUnit: TemperatureUnit = .fahrenheit
    // Supplied by ContentView: looks up the current location again (if that setting is on).
    var refreshLocation: () -> Void = {}

    // The first day after today with at least a 50% chance of rain, for the summary card.
    private var rainyDay: ForecastDay? {
        days.dropFirst().first { $0.rainChance >= 50 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Forecast")
                            .font(.largeTitle.bold())
                        Text("\(location.name) · Next 7 days")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Settings", systemImage: "gearshape") {
                        showingSettings = true
                    }
                    .labelStyle(.iconOnly)
                    .font(.title)
                    .foregroundStyle(.black)
                    .frame(width: 50, height: 50)
                    .background(.white, in: Circle())
                }
                .padding(.bottom, 8)

                // Spinner until the data arrives, then one row per day.
                if days.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    VStack(spacing: 0) {
                        ForEach(days) { day in
                            if day.id != days.first?.id {
                                Divider()
                            }
                            forecastRow(day)
                        }
                    }
                    .padding(.horizontal, 16)
                    .background(.background, in: RoundedRectangle(cornerRadius: 20))
                }

                // Only shown when rain is coming this week.
                if let rainyDay {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Rain arrives \(dayLabel(rainyDay))")
                            .font(.headline)
                        Text("\(rainyDay.rainChance)% chance of rain.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(.background, in: RoundedRectangle(cornerRadius: 20))
                }
            }
            .padding(24)
        }
        .background(Color.secondary.opacity(0.09))
        // Load on appear and whenever the city changes; pull down to refresh.
        .task(id: location.id) { await loadForecast() }
        .refreshable {
            refreshLocation()
            await loadForecast()
        }
        .onChange(of: temperatureUnit) { Task { await loadForecast() } }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }

    func loadForecast() async {
        do {
            days = try await OpenMeteo.weekForecast(for: location)
        } catch {
            print(error)
        }
    }

    // "Today" for the first row, then short weekday names: "Mon", "Tue", ...
    private func dayLabel(_ day: ForecastDay) -> String {
        if day.id == days.first?.id { return "Today" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: day.date) else { return day.date }
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    private func forecastRow(_ day: ForecastDay) -> some View {
        let symbol = weatherSymbol(for: day.code)
        return HStack(spacing: 10) {
            Text(dayLabel(day))
                .fontWeight(.semibold)
                .frame(minWidth: 48, alignment: .leading)

            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .foregroundStyle(symbol == "sun.max" ? Color.orange : Color.secondary)
                Text("\(day.rainChance)%")
                    .font(.caption2)
                    .foregroundStyle(.blue)
            }
            .frame(minWidth: 34)

            Text("\(day.low)\(temperatureUnit.label)")
                .foregroundStyle(.secondary)

            temperatureBar(for: day)

            Text("\(day.high)\(temperatureUnit.label)")
                .fontWeight(.semibold)
        }
        .font(.subheadline.monospacedDigit())
        .padding(.vertical, 12)
    }

    // All bars share one scale (the week's coldest low to hottest high),
    // so you can compare days at a glance.
    private func temperatureBar(for day: ForecastDay) -> some View {
        let low = days.map(\.low).min() ?? 0
        let high = days.map(\.high).max() ?? 1
        let span = CGFloat(max(1, high - low))

        return GeometryReader { geometry in
            Capsule()
                .fill(Color.secondary.opacity(0.16))
            Capsule()
                .fill(.blue)
                .frame(width: geometry.size.width * CGFloat(day.high - day.low) / span)
                .offset(x: geometry.size.width * CGFloat(day.low - low) / span)
        }
        .frame(height: 5)
    }
}

#Preview {
    ForecastView(location: SavedLocation.startingLocations[0])
}
