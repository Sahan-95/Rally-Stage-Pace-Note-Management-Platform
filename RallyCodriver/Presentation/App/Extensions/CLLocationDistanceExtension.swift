// Copyright ©2023 Rally Solutions. All rights reserved.

import CoreLocation

extension CLLocationDistance {
    func formattedDistance(_ units: String = DistanceUnitType.km.rawValue.lowercased()) -> String {
        let absoluteValue = abs(self)
        if absoluteValue >= 100 {
            return String(format: "%.2f \(units)",
                          self)
        } else {
            return String(format: "%.3f \(units)",
                          self)
        }
    }

    var formattedDistanceWithoutUnits: String {
        String(format: "%.3f",
               self)
    }

    var formattedGPSDistanceWithoutUnits: String {
        let absoluteValue = abs(self)
        if absoluteValue >= 100 {
            return String(format: "%.2f",
                          self)
        } else {
            return String(format: "%.3f",
                          self)
        }
    }
}
