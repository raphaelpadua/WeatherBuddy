import CoreLocation
import Combine

// Finds the phone's location for "Use current location".
// @Published: when `location` is set, any view watching it redraws.
final class LocationFinder: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var location: SavedLocation?
    private let manager = CLLocationManager()
    private var wanted = false

    override init() {
        super.init()
        manager.delegate = self
    }

    // Ask for permission the first time; once allowed, request a one-time location.
    func start() {
        wanted = true
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
        case .notDetermined: manager.requestWhenInUseAuthorization()
        default: break
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if wanted { start() }
    }

    // Got coordinates: look up the city name (reverse geocoding), then publish it.
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else { return }
        CLGeocoder().reverseGeocodeLocation(loc) { places, _ in
            let place = places?.first
            DispatchQueue.main.async {
                self.location = SavedLocation(
                    name: place?.locality ?? "Current Location",
                    region: [place?.administrativeArea, place?.country]
                        .compactMap { $0 }.joined(separator: ", "),
                    latitude: loc.coordinate.latitude,
                    longitude: loc.coordinate.longitude,
                    starred: false)
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print(error)
    }
}