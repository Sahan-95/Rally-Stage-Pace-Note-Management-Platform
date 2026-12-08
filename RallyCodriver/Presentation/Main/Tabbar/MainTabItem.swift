// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

protocol TabBarItemProtocol: Hashable, Equatable, CaseIterable {
    var description: String { get }
    var icon: Image? { get }
}

enum MainTabItem: TabBarItemProtocol {
    case home
    case documents
    case settings

    var description: String {
        switch self {
            case .home: return String.titleTabbarHome
            case .documents: return String.titleTabbarDocuments
            case .settings: return String.titleTabbarSettings
        }
    }

    var icon: Image? {
        switch self {
            case .home: return Image.iconTabbarHome
            case .documents: return Image.iconTabbarDocuments
            case .settings: return Image.iconTabbarSettings
        }
    }
}
