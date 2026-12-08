// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum CanvasScrollType: CaseIterable, Comparable, Codable {
    case fullPage
    case roll

    var rawValue: String {
        switch self {
            case .fullPage: return .fullPage
            case .roll: return .roll
        }
    }
}
