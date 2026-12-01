import SwiftUI

// Today tab: current conditions, an hourly strip, and a grid of details.
struct TodayView: View {
    let location: SavedLocation
    // @State: when the API result is assigned here, SwiftUI redraws the screen.
    @State private var weather = TodayWeather()
    @State private var showingSettings = false
    @AppStorage("temperatureUnit") private var temperatureUnit: TemperatureUnit = .fahrenheit
    @AppStorage("windSpeedUnit") private var windSpeedUnit: WindSpeedUnit = .mph
    // Supplied by ContentView: looks up the current location again (if that setting is on).
    var refreshLocation: () -> Void = {}

    var body: some View {
        ScrollView {
            // One VStack, evenly spaced; the whole screen shares a 20pt side margin.
            VStack(spacing: 16) {
                HStack {
                    Text(location.name)
                        .font(.largeTitle)
                        .bold()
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

                // scaledToFit keeps each picture's shape (rainy isn't square).
                Image(chooseBuddy(code: weather.code))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)

                VStack(spacing: 4) {
                    HStack {
                        Text("\(Int(weather.temperature.rounded()))°")
                            .font(.title)
                            .fontWeight(.semibold)
                        Image(systemName: weatherSymbol(for: weather.code))
                            .font(.title2)
                    }
                    Text("H: \(Int(weather.high.rounded()))°   L: \(Int(weather.low.rounded()))°")
                        .font(.subheadline)
                }

                // Hourly forecast: a sideways-scrolling row, one column per hour.
                VStack(alignment: .leading, spacing: 12) {
                    Text("Hourly forecast")
                        .font(.title2)
                        .bold()
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(weather.hours) { hour in
                                VStack(spacing: 8) {
                                    Text(formatTime(date: hour.time))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    Image(systemName: weatherSymbol(for: hour.code))
                                        .font(.title)
                                        .frame(height: 36)
                                    Text("\(Int(hour.temperature.rounded()))°")
                                        .font(.title3)
                                        .bold()
                                }
                            }
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white, in: RoundedRectangle(cornerRadius: 16))

                // Details card: rain, humidity, UV and wind in a 2x2 grid.
                Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 12) {
                    GridRow {
                        detail("Chance of Rain", "\(weather.rainChance)%")
                        detail("Humidity", "\(weather.humidity)%")
                    }
                    Divider()
                    GridRow {
                        detail("UV index", "\(Int(weather.uvIndex.rounded()))")
                        detail("Wind", "\(Int(weather.windMax.rounded())) \(windSpeedUnit.label)")
                    }
                }
                .padding()
                .background(.white, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .background(Color.lightGrayBackground)
        // Load when the screen appears or the city changes, and reload when units change.
        .task(id: location.id) { await loadWeather() }
        // Pull down: find the location again and reload the weather.
        .refreshable {
            refreshLocation()
            await loadWeather()
        }
        .onChange(of: temperatureUnit) { Task { await loadWeather() } }
        .onChange(of: windSpeedUnit) { Task { await loadWeather() } }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }

    // One cell of the details card: a small gray label over a big value.
    private func detail(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2)
                .bold()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    func loadWeather() async {
        do {
            weather = try await OpenMeteo.todayWeather(for: location)
        } catch {
            print(error)
        }
    }
}

// "2026-11-29T09:00" -> "9:00"
private func formatTime(date: String) -> String {
    let time = date.suffix(5)
    return String(time.hasPrefix("0") ? time.dropFirst() : time)
}

private func chooseBuddy(code: Int) -> ImageResource {
    switch code {
    case 0: return ImageResource.sunnyBuddy
    case 1, 2, 3, 45, 48: return ImageResource.cloudyBuddy
    case 51...67, 80...82: return ImageResource.rainyBuddy
    case 71...77, 85, 86: return ImageResource.snowyBuddy
    case 95...99: return ImageResource.rainyBuddy
    default: return ImageResource.hotBuddy
    }
}

#Preview {
    TodayView(location: SavedLocation.startingLocations[0])
}
