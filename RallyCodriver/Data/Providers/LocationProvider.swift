// Copyright ©2023 Rally Solutions. All rights reserved.

import CoreLocation
import Combine
import CoreMotion


final class LocationProvider: NSObject, LocationProviderProtocol, CLLocationManagerDelegate {
    var measurementSystem: DistanceUnitType = .km {
        didSet {
            if oldValue != measurementSystem {
                previousLocation = nil
                partialDistanceMovedSubject.send(0)
                totalDistanceMovedSubject.send(0)
            }
        }
    }

    var isGPSAuthorizated: Bool {
        locationManager.authorizationStatus == .authorizedAlways ||
        locationManager.authorizationStatus == .authorizedWhenInUse
    }

    var isGPSActive: Bool {
        isGPSActiveSubject.value
    }

    var totalDistancePublisher: AnyPublisher<CLLocationDistance, Never> {
        totalDistanceMovedSubject.eraseToAnyPublisher()
    }

    var partialDistancePublisher: AnyPublisher<CLLocationDistance, Never> {
        partialDistanceMovedSubject.eraseToAnyPublisher()
    }

    private let locationManager = CLLocationManager()
    private var previousLocation: CLLocation?
    private let movementSpeedThreshold: Double = 1 // 3.6 km/h
    private let measureKMToMiles = 0.621371
    private let measureMilesToKM = 1.60934

    // Distance in meters
    private let totalDistanceMovedSubject = CurrentValueSubject<CLLocationDistance, Never>(0)
    private let partialDistanceMovedSubject = CurrentValueSubject<CLLocationDistance, Never>(0)
    private let isGPSActiveSubject = CurrentValueSubject<Bool, Never>(false)

    override init() {
        super.init()
        setupLocationManager()
    }

    func startUpdatingLocation() {
        switch locationManager.authorizationStatus {
            case .restricted, .denied, .notDetermined:
                locationManager.requestWhenInUseAuthorization()
                isGPSActiveSubject.send(false)

            case .authorizedWhenInUse:
                isGPSActiveSubject.send(true)
                startUpdatingDistances()
                locationManager.startUpdatingLocation()
                locationManager.requestAlwaysAuthorization()

            case .authorizedAlways:
                if !isGPSActiveSubject.value {
                    isGPSActiveSubject.send(true)
                    startUpdatingDistances()
                    locationManager.startUpdatingLocation()
                }

            default: break
        }
    }

    func stopUpdatingLocation() {
        isGPSActiveSubject.send(false)
        locationManager.stopUpdatingLocation()
    }

    func resetAllDistanceLocations() {
        previousLocation = nil

        resetTotalDistanceLocation()
        resetPartialDistanceLocation()
    }

    func resetTotalDistanceLocation() {
        totalDistanceMovedSubject.send(0)
    }

    func resetPartialDistanceLocation() {
        partialDistanceMovedSubject.send(0)
    }

    internal func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latestLocation = locations.last,
              latestLocation.speed >= movementSpeedThreshold else { return }

        var distanceFromPrevious: CLLocationDistance = .zero
        if let previousLocation {
            distanceFromPrevious = latestLocation.distance(from: previousLocation)
        }

        previousLocation = latestLocation

        if distanceFromPrevious >= 1 {
            var measureDistance = distanceFromPrevious / 1000

            switch Locale.current.measurementSystem {
                case .metric where measurementSystem != .km:
                    // Convert KM to MI
                    measureDistance = measureDistance * measureKMToMiles

                case .uk where measurementSystem != .mile, .us where measurementSystem != .mile:
                    // Convert MI to KM
                    measureDistance = measureDistance * measureMilesToKM

                default:
                    break
            }

            //print("LocationProvider total distance moved: \(totalDistanceMovedSubject.value + measureDistance)")
            partialDistanceMovedSubject.send(partialDistanceMovedSubject.value + measureDistance)
            totalDistanceMovedSubject.send(totalDistanceMovedSubject.value + measureDistance)
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
            case .restricted, .denied, .notDetermined:
                locationManager.requestWhenInUseAuthorization()
                isGPSActiveSubject.send(false)

            case .authorizedWhenInUse:
                isGPSActiveSubject.send(true)
                locationManager.requestAlwaysAuthorization()

            default: break
        }
    }

    internal func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location update failed with error: \(error.localizedDescription)")
    }


    // MARK: - Private functions
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.pausesLocationUpdatesAutomatically = true
        locationManager.showsBackgroundLocationIndicator = true
    }

    private func startUpdatingDistances() {
        totalDistanceMovedSubject.send(totalDistanceMovedSubject.value)
        resetPartialDistanceLocation()
    }
}
