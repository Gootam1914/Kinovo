import Foundation
#if canImport(CoreLocation)
import CoreLocation

/// CoreLocation-backed one-shot location provider. Uses the modern async
/// `CLLocationUpdate` sequence and requests only when-in-use precision.
final class LocationService: NSObject, LocationServing, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var pending: [CheckedContinuation<Coordinate, Error>] = []

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }
    func requestWhenInUseAuthorization() { manager.requestWhenInUseAuthorization() }

    func currentCoordinate() async throws -> Coordinate {
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Coordinate, Error>) in
            pending.append(cont)
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        let coord = Coordinate(latitude: loc.coordinate.latitude, longitude: loc.coordinate.longitude)
        drain { $0.resume(returning: coord) }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        drain { $0.resume(throwing: KinovoError.permissionDenied("location")) }
    }

    private func drain(_ body: (CheckedContinuation<Coordinate, Error>) -> Void) {
        let waiting = pending; pending.removeAll()
        waiting.forEach(body)
    }
}
#endif

/// San Francisco default for previews / Simulator.
final class MockLocationService: LocationServing {
    func requestWhenInUseAuthorization() {}
    func currentCoordinate() async throws -> Coordinate { Coordinate(latitude: 37.7749, longitude: -122.4194) }
}
