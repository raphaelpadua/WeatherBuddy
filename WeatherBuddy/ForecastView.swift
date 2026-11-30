import SwiftUI

struct ForecastView: View {
    private let days = [
        Day(label: "Today", symbol: "sun.max", rainChance: 10, low: 57, high: 68),
        Day(label: "Wed", symbol: "sun.max", rainChance: 5, low: 57, high: 70),
        Day(label: "Thu", symbol: "cloud", rainChance: 20, low: 59, high: 66),
        Day(label: "Fri", symbol: "cloud.rain", rainChance: 80, low: 55, high: 63),
        Day(label: "Sat", symbol: "cloud.rain", rainChance: 65, low: 54, high: 61),
        Day(label: "Sun", symbol: "cloud", rainChance: 25, low: 55, high: 64),
        Day(label: "Mon", symbol: "sun.max", rainChance: 10, low: 57, high: 68)
    ]

    private var weeklyRange: ClosedRange<Int> {
        (days.map(\.low).min() ?? 0)...(days.map(\.high).max() ?? 1)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Forecast")
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("San Francisco · Next 7 days")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.bottom, 8)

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

                VStack(alignment: .leading, spacing: 4) {
                    Text("Rain arrives Friday")
                        .font(.headline)
                    Text("Enjoy the sunshine before the weekend.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.background, in: RoundedRectangle(cornerRadius: 20))
            }
            .padding(24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(Color.secondary.opacity(0.09), ignoresSafeAreaEdges: .all)
    }

    private func forecastRow(_ day: Day) -> some View {
        HStack(spacing: 10) {
            Text(day.label)
                .fontWeight(.semibold)
                .frame(minWidth: 48, alignment: .leading)

            VStack(spacing: 3) {
                Image(systemName: day.symbol)
                    .foregroundStyle(day.symbol == "sun.max" ? Color.orange : Color.secondary)
                    .accessibilityHidden(true)
                Text("\(day.rainChance)%")
                    .font(.caption2)
                    .foregroundStyle(.blue)
                    .accessibilityLabel("\(day.rainChance) percent chance of rain")
            }
            .frame(minWidth: 34)

            Text("\(day.low)°F")
                .foregroundStyle(.secondary)
                .accessibilityLabel("Low \(day.low) degrees Fahrenheit")

            temperatureBar(for: day)
                .accessibilityHidden(true)

            Text("\(day.high)°F")
                .fontWeight(.semibold)
                .accessibilityLabel("High \(day.high) degrees Fahrenheit")
        }
        .font(.subheadline.monospacedDigit())
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    private func temperatureBar(for day: Day) -> some View {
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

    private struct Day: Identifiable {
        var id: String { label }

        let label: String
        let symbol: String
        let rainChance: Int
        let low: Int
        let high: Int
    }
}

private struct ForecastView_Previews: PreviewProvider {
    static var previews: some View {
        ForecastView()
    }
}
