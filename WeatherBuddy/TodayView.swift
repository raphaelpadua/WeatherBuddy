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
        GeometryReader { metrics in
        ScrollView {
        VStack{
            HStack{
                Text(location.name).font(.largeTitle).fontWeight(.bold)
                    .padding()
                Spacer()
                Button("Settings", systemImage: "gearshape"){
                    showingSettings = true
                }
                .font(.title)
                    .foregroundStyle(Color.black)
                    .frame(width: 50, height: 50)
                    .background(Color.white)
                    .clipShape(Circle())
                    .labelStyle(.iconOnly)
                    .padding()
            }
            .padding(.bottom, 25)
            Image(chooseBuddy(code: weather.code))
                .resizable()
                .frame(width: 200, height: 200)
            HStack{
                Text("\(Int(weather.temperature.rounded()))°")
                    .foregroundStyle(Color.black)
                    .font(.title)
                    .fontWeight(.semibold)
                Image(systemName: weatherSymbol(for: weather.code))
                    .font(.title2)
            }
            Text("H: \(Int(weather.high.rounded()))°   L:  \(Int(weather.low.rounded()))°")
                .font(.subheadline)

                // Hourly forecast: a sideways-scrolling row, one column per hour.
                VStack {
                    Text("Hourly forecast")
                        .font(.title)
                        .bold()
                        .padding(.top, 10)
                    ScrollView(.horizontal){
                        LazyHStack(alignment: .top, spacing: 15){
                            ForEach(weather.hours){ hour in
                                VStack(){
                                    Text(formatTime(date: hour.time))
                                        .font(.subheadline)
                                        .foregroundStyle(Color.secondary)
                                        .padding(.bottom, 5)
                                    Image(systemName: weatherSymbol(for: hour.code))
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 50, height: 50)
                                        .padding(3)
                                    Text("\(Int(hour.temperature.rounded()))°")
                                        .font(.title2)
                                        .bold()
                                        .padding(5)
                                }
                            }

                        }
                    }
                }
                .frame(width: metrics.size.width * 0.9, height: 200)
                .background(Color.white)
                .clipShape(.rect(cornerRadius: 16))

            // Details card: rain, humidity, UV and wind in a 2x2 grid.
            VStack{
                HStack{
                    VStack{
                        Text("Chance of Rain")
                            .font(.footnote)
                            .padding(.bottom, 4)
                            .foregroundStyle(Color.secondary)
                        Text("\(weather.rainChance)%")
                                .font(.title2)
                                .bold()
                    }
                        .padding()
                        .frame(width:metrics.size.width * 0.43, height: 70, alignment: .leading)
                    VStack{
                        Text("Humidity")
                            .padding(.bottom, 4)
                            .font(.footnote)
                            .foregroundStyle(Color.secondary)
                        Text("\(weather.humidity)%").font(.title2)
                            .bold()
                    }
                    .padding()
                        .frame(width:metrics.size.width * 0.43, height: 70, alignment: .leading)

                }
                Divider()
                HStack{
                    VStack{
                        Text("UV index")
                            .font(.footnote)
                            .padding(.bottom, 4)
                            .foregroundStyle(Color.secondary)
                        Text("\(Int(weather.uvIndex.rounded()))")
                                .font(.title2)
                                .bold()
                    }
                        .padding()
                        .frame(width:metrics.size.width * 0.40, height: 75, alignment: .leading)
                    VStack{
                        Text("Wind              ")
                            .font(.footnote)
                            .padding(.bottom, 4)
                            .foregroundStyle(Color.secondary)
                        Text("\(Int(weather.windMax.rounded())) \(windSpeedUnit.label)").font(.title2)
                            .bold()
                    }
                        .padding()
                        .frame(width:metrics.size.width * 0.40, height: 75, alignment: .leading)


                }
            }
            .frame(width: metrics.size.width * 0.9, height: 150)
            .background(Color.white)
            .clipShape(.rect(cornerRadius: 16))


            Spacer()
        }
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
