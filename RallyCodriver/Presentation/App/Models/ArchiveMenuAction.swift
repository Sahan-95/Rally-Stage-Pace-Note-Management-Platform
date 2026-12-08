// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

enum ArchiveMenuAction {
    case rename
    case move
    case copy
    case delete
    case share
    case addActiveDocument
    case removeActiveDocument

    static var allFoldersActions: [ArchiveMenuAction] {
        [.rename, .move, .copy, .delete]
    }

    static var allFilesActions: [ArchiveMenuAction] {
        [.addActiveDocument, .rename, .move, .copy, .delete, .share]
    }

    static var allFilesActionsActiveDocumnet: [ArchiveMenuAction] {
        [.removeActiveDocument, .rename, .move, .copy, .delete, .share]
    }

    var title: String {
        switch self {
            case .rename:
                return String.documentsRenameFile
            case .move:
                return String.moveTo
            case .copy:
                return String.copyTo
            case .delete:
                return String.moveToTrash
            case .share:
                return String.share
            case .addActiveDocument:
                return String.documentActiveAdd
            case .removeActiveDocument:
                return String.documentActiveRemove
        }
    }

    var color: Color {
        switch self {
            case .delete:
                return .colorRed
            default:
                return .colorTextTabbar
        }
    }
}
