// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol SecureStoreProviderProtocol {
    func get(for key: SecureStoreKey) -> NSString?
    func set(_ value: String, for key: SecureStoreKey)
    func removeValue(for: SecureStoreKey)
    func removeAll()
}

enum SecureStoreKey: String {
    case userName = "userName"
    case user = "user"
    case password = "pass"
    case token = "token"
    case biometricAccessEnabled = "biometricAccessEnabled"
    case language = "language"
}
