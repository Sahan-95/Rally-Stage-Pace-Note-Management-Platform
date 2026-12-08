// Copyright ©2023 Rally Solutions. All rights reserved.

import PencilKit
import SwiftUI

// MARK: - ToolbarItem Protocol -
protocol ToolbarItem: Codable {
    var id: String { get }
    var icon: Image? { get }
    var isSelectable: Bool { get set }
    var isActive: Bool { get }
}
