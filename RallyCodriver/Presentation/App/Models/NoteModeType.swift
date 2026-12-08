// Copyright ©2023 Rally Innovation. All rights reserved.

import SwiftUI

enum NoteModeType: CaseIterable, Comparable {
    case N
    case R
    case P

    var title: String {
        switch self {
            case .N: return .modeN
            case .R: return .modeR
            case .P: return .modeP
        }
    }

    var color: Color {
        switch self {
            case .N: return .colorGreen
            case .R: return .colorPrimary
            case .P: return .colorBlue
        }
    }
}
