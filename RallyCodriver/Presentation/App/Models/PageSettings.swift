// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

// MARK: - PageCounter Type -
enum PageCounterType: CaseIterable, Comparable, Codable {
    case foward
    case backward

    var rawValue: String {
        switch self {
            case .foward: return String.foward
            case .backward: return String.backward
        }
    }
}

// MARK: - PageCounterAlignment Type -
enum PageCounterAlignment: Codable {
    case topLeading
    case topTrailing
    case bottomLeading
    case bottomTrailing

    init(alignment: Alignment) {
        switch alignment {
            case .topLeading:
                self = .topLeading
            case .topTrailing:
                self = .topTrailing
            case .bottomLeading:
                self = .bottomLeading
            case .bottomTrailing:
                self = .bottomTrailing
            default:
                self = .bottomTrailing
        }
    }

    var alignment: Alignment {
        switch self {
            case .topLeading:
                return Alignment.topLeading
            case .topTrailing:
                return Alignment.topTrailing
            case .bottomLeading:
                return Alignment.bottomLeading
            case .bottomTrailing:
                return Alignment.bottomTrailing
        }
    }
}

// MARK: - PageSettings -
struct PageSettings: Codable {
    var backgroundColor: Color = .white
    var lineWidth: CGFloat = 2
    var lineColor: Color = .grayMedium
    var isReadingLineActive: Bool = false
    var readingLine: Int = -1
    var readingLineColor: Color = .grayLightest
    var isGridActive: Bool = false
    var gridColor: Color = .grayMedium
    var gridWidth: CGFloat = 2
}
