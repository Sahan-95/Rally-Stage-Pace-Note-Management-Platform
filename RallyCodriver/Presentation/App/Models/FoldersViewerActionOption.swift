// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

enum FoldersViewerActionOption: CaseIterable {
    case importArchives
    case createDocument

    var title: String {
        switch self {
            case .importArchives:
                return String.importTo.capitalized
            case .createDocument:
                return String.titleNewDocument.capitalized
        }
    }
}
