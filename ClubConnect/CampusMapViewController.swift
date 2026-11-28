import UIKit
import CoreLocation
import MapKit

final class CampusMapViewController: UIViewController, CLLocationManagerDelegate {
    @IBOutlet weak var mapView: MKMapView!
    @IBOutlet weak var distanceLabel: UILabel!

    private let locationManager = CLLocationManager()
    private let campus = CLLocation(latitude: 14.6038, longitude: 120.9855)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Campus Map"
        let coordinate = campus.coordinate
        mapView.setRegion(MKCoordinateRegion(center: coordinate, latitudinalMeters: 1800, longitudinalMeters: 1800), animated: false)
        let pin = MKPointAnnotation()
        pin.coordinate = coordinate
        pin.title = "FEU Manila Campus"
        mapView.addAnnotation(pin)
        distanceLabel.text = "Checking your location…"
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        case .denied, .restricted:
            distanceLabel.text = "Allow location access in Settings to see your distance."
        case .notDetermined:
            distanceLabel.text = "Waiting for location permission…"
        @unknown default:
            distanceLabel.text = "Location permission is unavailable."
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let currentLocation = locations.last else { return }
        let meters = currentLocation.distance(from: campus)
        distanceLabel.text = String(format: "You are %.0f meters from FEU Manila Campus.", meters)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        distanceLabel.text = "Could not get your location. Try again in Simulator."
        print("Location failed: \(error.localizedDescription)")
    }
}
