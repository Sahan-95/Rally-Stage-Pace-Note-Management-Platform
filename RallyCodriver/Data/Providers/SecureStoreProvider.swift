// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

class SecureStoreProvider: SecureStoreProviderProtocol {
    @Injected private var secureDataSource: SecureDataSourceProtocol

    func get(for key: SecureStoreKey) -> NSString? {
        do {
            return try (secureDataSource.get(key.rawValue) as? NSString)
        } catch let error {
            print("SecureStoreProvider error: \(error)")
            return "false" as NSString
        }
    }

    func set(_ value: String, for key: SecureStoreKey) {
        do {
            try secureDataSource
                .accessibility(.whenUnlocked)
                .set(value, key: key.rawValue)
        } catch let error {
            print("SecureStoreProvider error: \(error)")
        }
    }

    func removeValue(for key: SecureStoreKey) {
        do {
            try secureDataSource.remove(key.rawValue)
        } catch let error {
            print("Remove SecureStoreProvider key error: \(error)")
        }
    }

    func removeAll() {
        do {
            try secureDataSource.removeAll()
        } catch let error {
            print("Clear SecureStoreProvider error: \(error)")
        }
    }
}
