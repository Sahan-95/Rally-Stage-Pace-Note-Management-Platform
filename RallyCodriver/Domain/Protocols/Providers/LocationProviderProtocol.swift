// Copyright ©2023 Rally Solutions. All rights reserved.

import CoreLocation
import Combine

protocol LocationProviderProtocol: AnyObject {
    var measurementSystem: DistanceUnitType { get set }
    var isGPSAuthorizated: Bool { get }
    var isGPSActive: Bool { get }
    var totalDistancePublisher: AnyPublisher<CLLocationDistance, Never> { get }
    var partialDistancePublisher: AnyPublisher<CLLocationDistance, Never> { get }
    
    func startUpdatingLocation()
    func stopUpdatingLocation()
    func resetAllDistanceLocations()
    func resetTotalDistanceLocation()
    func resetPartialDistanceLocation()
}
