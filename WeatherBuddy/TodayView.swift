import SwiftUI

// Placeholder until the Today screen is built.
struct TodayView: View {
    @Binding var locations: [SavedLocation]
    @Binding var starredLocation: SavedLocation
    @State private var detailedWeather: DetailedWeather = DetailedWeather.emptyDetailedWeather()
    @State private var showingSettings = false
    @StateObject private var finder = LocationFinder()
    @AppStorage("temperatureUnit") private var temperatureUnit: TemperatureUnit = .fahrenheit
    @AppStorage("windSpeedUnit") private var windSpeedUnit: WindSpeedUnit = .mph
    @AppStorage("useCurrentLocation") private var useCurrentLocation = false

    private var activeLocation: SavedLocation {
        (useCurrentLocation ? finder.location : nil) ?? starredLocation
    }
    private var selectedCity = "San Francisco"
    private var weatherBuddyImage = "AppIcon"
    
    var body: some View {
        GeometryReader { metrics in
        VStack{
            HStack{
                Text(activeLocation.name).font(.largeTitle).fontWeight(.bold)
                    .padding()
                Spacer()
                Button("Settings", systemImage: "gearshape"){
                    showingSettings = true
                }
                .font(.title)
                    .foregroundStyle(Color.black)
                    .frame(width: 50, height: 50)
                    .backgroundStyle(.regularMaterial)
                    .background(Color.white)
                    .clipShape(Circle())
                    .labelStyle(.iconOnly)
                    .padding()
            }
            .padding(.bottom, 25)
            Image(.temp)
                .resizable()
                .frame(width: 200, height: 200)
            HStack{
                Text(String(detailedWeather.currentTemperature) + "째")
                    .foregroundStyle(Color.black)
                    .font(.title)
                    .fontWeight(.semibold)
                Image(systemName: weatherSymbol(for: Int(detailedWeather.currentCode)))
                    .font(.title2)
            }
            Text("H: \(Int(detailedWeather.dailyTemperatureMax[0]))째   L:  \(Int(detailedWeather.dailyTemperatureMin[0]))째")
                .font(.subheadline)
        
                VStack {
                    Text("Hourly forecast")
                        .font(.title)
                        .bold()
                        .padding(.top, 10)
                    ScrollView(.horizontal){
                        LazyHStack(alignment: .top, spacing: 15){
                            ForEach(detailedWeather.hourlyInfo, id: \.0){ htime, htemp, hcode in
                                VStack(){
                                    Text(formatTime(date: htime))
                                        .font(.subheadline)
                                        .foregroundStyle(Color.secondary)
                                        .padding(.bottom, 5)
                                    Image(systemName: weatherSymbol(for: Int(hcode)))
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 50, height: 50)
                                        .padding(3)
                                    Text("\(Int(htemp))째")
                                        .font(.title2)
                                        .bold()
                                        .padding(5)
                                }
                            }
                            
                        }
                    } // scroll view container
                } // hourly forecast container
                .frame(width: metrics.size.width * 0.9, height: 200)
                .background(Color.white)
                .clipShape(.rect(cornerRadius: 16))
            
            VStack{
                HStack{
                    VStack{
                        Text("Chance of Rain")
                            .font(.footnote)
                            .padding(.bottom, 4)
                            .foregroundStyle(Color.secondary)
                        Text("\(Int(detailedWeather.dailyPrecipitationProbabilityMax[0]))%")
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
                        Text("\(Int(detailedWeather.currentRelativeHumidity))%").font(.title2)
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
                        Text("\(Int(detailedWeather.dailyUVIndexMax[0]))%")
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
                        Text("\(Int(detailedWeather.dailyWindSpeedMax[0])) \(windSpeedUnit.label)").font(.title2)
                            .bold()
                    }
                        .padding()
                        .frame(width:metrics.size.width * 0.40, height: 75, alignment: .leading)
                        
                    
                }
            } // infomation container
            .frame(width: metrics.size.width * 0.9, height: 150)
            .background(Color.white)
            .clipShape(.rect(cornerRadius: 16))
            
            
            Spacer()
        } // whole screen container
            .background(Color.lightGrayBackground)
            .task {
                if useCurrentLocation { finder.start() }
                await loadDetailedWeather()
            }
            .refreshable { await loadDetailedWeather()}
            .onChange(of: temperatureUnit) { Task { await loadDetailedWeather() } }
            .onChange(of: windSpeedUnit) { Task { await loadDetailedWeather() } }
            .onChange(of: useCurrentLocation) {
                if useCurrentLocation { finder.start() } else { Task { await loadDetailedWeather() } }
            }
            .onChange(of: finder.location?.latitude) { Task { await loadDetailedWeather() } }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }
    private func notShowingSettings() {
        showingSettings = false
    }
    func loadDetailedWeather() async {
        do {
            detailedWeather = try await OpenMeteo.detailedWeather(for: activeLocation)
        }
        catch (let error){
            print(error)
        }
    }
}

private func formatTime(date: String) -> Substring{
    if let index = date.index(date.endIndex, offsetBy: -5, limitedBy: date.startIndex) {
        if (date[index] == "0"){
            return date.suffix(4)
        } else {
            return date.suffix(5)
        }
    } else {
        return " "
    }
}


#Preview {
    @Previewable @State var previewLocations = SavedLocation.startingLocations
    @Previewable @State var previewStarredLocation = SavedLocation.startingStarredLocation
    TodayView(locations: $previewLocations, starredLocation: $previewStarredLocation)
}