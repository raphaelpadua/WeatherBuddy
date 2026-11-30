import SwiftUI

struct ForecastView: View {
    let location: SavedLocation
    @State private var days: [ForecastDay] = []
    @State private var showingSettings = false
    @AppStorage("temperatureUnit") private var temperatureUnit: TemperatureUnit = .fahrenheit

    private var weeklyRange: ClosedRange<Int> {
        (days.map(\.low).min() ?? 0)...(days.map(\.high).max() ?? 1)
    }

    /// The first day from tomorrow on with a good chance of rain.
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
                            .accessibilityAddTraits(.isHeader)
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
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(Color.secondary.opacity(0.09), ignoresSafeAreaEdges: .all)
        .task(id: location.id) { await loadForecast() }
        .refreshable { await loadForecast() }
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

    /// "Today", then "Mon", "Tue", ...
    private func dayLabel(_ day: ForecastDay) -> String {
        if day.id == days.first?.id { return "Today" }
        let parser = DateFormatter()
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: day.date) else { return day.date }
        let formatter = DateFormatter()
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
                    .accessibilityHidden(true)
                Text("\(day.rainChance)%")
                    .font(.caption2)
                    .foregroundStyle(.blue)
                    .accessibilityLabel("\(day.rainChance) percent chance of rain")
            }
            .frame(minWidth: 34)

            Text("\(day.low)\(temperatureUnit.label)")
                .foregroundStyle(.secondary)
                .accessibilityLabel("Low \(day.low) degrees")

            temperatureBar(for: day)
                .accessibilityHidden(true)

            Text("\(day.high)\(temperatureUnit.label)")
                .fontWeight(.semibold)
                .accessibilityLabel("High \(day.high) degrees")
        }
        .font(.subheadline.monospacedDigit())
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    private func temperatureBar(for day: ForecastDay) -> some View {
        let range = weeklyRange
        let span = CGFloat(max(1, range.upperBound - range.lowerBound))
        let start = CGFloat(day.low - range.lowerBound) / span
        let length = CGFloat(day.high - day.low) / span

        return GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.secondary.opacity(0.16))
                Capsule()
                    .fill(.blue)
                    .frame(width: geometry.size.width * length)
                    .offset(x: geometry.size.width * start)
            }
        }
        .frame(height: 5)
    }
}

#Preview {
    ForecastView(location: SavedLocation.startingLocations[0])
}
