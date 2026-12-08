// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

// MARK: - Tool Eraser Type -
enum ToolEraserType: CaseIterable, Comparable, Codable {
    case pixel
    case vector

    var rawValue: String {
        switch self {
            case .pixel: return String.pixel
            case .vector: return String.stroke
        }
    }
}
