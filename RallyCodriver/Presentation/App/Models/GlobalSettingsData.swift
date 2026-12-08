// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum GlobalSettingsOptions: Codable {
    case appSettings
    case profile
    case defaultNotebook
    case trash

    var toString: String {
        switch self {
            case .appSettings: return .settingsApp
            case .profile: return .settingsCodriverProfile
            case .defaultNotebook: return .settingsNotebooks
            case .trash: return .settingsTrash
        }
    }
}
