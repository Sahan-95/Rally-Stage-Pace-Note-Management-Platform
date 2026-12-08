// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum ContactOptions: Codable {
    case userManual
    case privacyPolicy
    case legalTermns
    case sendEmail
    
    var toString: String {
        switch self {
            case .userManual: return .userManual
            case .privacyPolicy: return .privacyPolitics
            case .legalTermns: return .legalText
            case .sendEmail: return .sendEmail
        }
    }
}
