// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum DistanceUnitType: CaseIterable, Comparable, Codable {
    case km
    case mile

    var rawValue: String {
        switch self {
            case .km: return String.km
            case .mile: return String.mile
        }
    }
}
