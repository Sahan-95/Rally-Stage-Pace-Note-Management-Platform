// Copyright ©2023 Rally Solutions. All rights reserved.

import PencilKit
import SwiftUI

// MARK: - ToolbarAction Type -
enum ToolbarActionType: Codable {
    case undo
    case redo
    case gps
    case magicButtons
    case settings
    case timeSplit
    case managePages
    case toolsSelector
}

// MARK: - ToolbarAction -
struct ToolbarAction: ToolbarItem, Codable {
    var id = UUID().uuidString
    var type: ToolbarActionType
    var isSelectable = false
    private(set) var isActive = false

    var icon: Image? {
        switch type {
            case .undo: return .iconNotesUndo
            case .redo: return .iconNotesRedo
            case .gps: return .iconNotesGPS
            case .magicButtons: return .iconNotesMagicButtons
            case .settings: return .iconSettings
            case .timeSplit: return .iconTimeSplit
            case .managePages: return .iconNotesPages
            case .toolsSelector: return nil
        }
    }

    mutating func toogleIsActive() {
        if isSelectable {
            isActive = !isActive
        }
    }
}
