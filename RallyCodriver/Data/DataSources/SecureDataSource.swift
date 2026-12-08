// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import KeychainAccess

protocol SecureDataSourceProtocol {
    func get(_ key: String, ignoringAttributeSynchronizable: Bool) throws -> String?
    func set(_ value: String, key: String, ignoringAttributeSynchronizable: Bool) throws
    func remove(_ key: String, ignoringAttributeSynchronizable: Bool) throws
    func removeAll() throws
    func accessibility(_ accessibility: SecureDataSourceAccessibility) -> SecureDataSourceProtocol
}

extension SecureDataSourceProtocol {
    func get(_ key: String) throws -> String? {
        try? get(key, ignoringAttributeSynchronizable: true)
    }

    func set(_ value: String, key: String) throws {
        try? set(value, key: key, ignoringAttributeSynchronizable: true)
    }

    func remove(_ key: String) throws {
        try? remove(key, ignoringAttributeSynchronizable: true)
    }
}

extension Keychain: SecureDataSourceProtocol {
    func accessibility(_ accessibility: SecureDataSourceAccessibility) -> SecureDataSourceProtocol {
        self.accessibility(mapToAccessibility(from: accessibility))
    }

    private func mapToAccessibility(from accessibility: SecureDataSourceAccessibility) -> Accessibility {
        switch accessibility {
            case .whenUnlocked: return .whenUnlocked
            case .afterFirstUnlock: return .afterFirstUnlock
            case .always: return .always
            case .whenPasscodeSetThisDeviceOnly: return .whenPasscodeSetThisDeviceOnly
            case .whenUnlockedThisDeviceOnly: return .whenUnlockedThisDeviceOnly
            case .afterFirstUnlockThisDeviceOnly: return .afterFirstUnlockThisDeviceOnly
            case .alwaysThisDeviceOnly: return .alwaysThisDeviceOnly
        }
    }
}

enum SecureDataSourceAccessibility {
    /**
     Item data can only be accessed
     while the device is unlocked. This is recommended for items that only
     need be accesible while the application is in the foreground. Items
     with this attribute will migrate to a new device when using encrypted
     backups.
     */
    case whenUnlocked

    /**
     Item data can only be
     accessed once the device has been unlocked after a restart. This is
     recommended for items that need to be accesible by background
     applications. Items with this attribute will migrate to a new device
     when using encrypted backups.
     */
    case afterFirstUnlock

    /**
     Item data can always be accessed
     regardless of the lock state of the device. This is not recommended
     for anything except system use. Items with this attribute will migrate
     to a new device when using encrypted backups.
     */
    @available(macCatalyst, unavailable)
    case always

    /**
     Item data can
     only be accessed while the device is unlocked. This class is only
     available if a passcode is set on the device. This is recommended for
     items that only need to be accessible while the application is in the
     foreground. Items with this attribute will never migrate to a new
     device, so after a backup is restored to a new device, these items
     will be missing. No items can be stored in this class on devices
     without a passcode. Disabling the device passcode will cause all
     items in this class to be deleted.
     */
    @available(iOS 8.0, OSX 10.10, *)
    case whenPasscodeSetThisDeviceOnly

    /**
     Item data can only
     be accessed while the device is unlocked. This is recommended for items
     that only need be accesible while the application is in the foreground.
     Items with this attribute will never migrate to a new device, so after
     a backup is restored to a new device, these items will be missing.
     */
    case whenUnlockedThisDeviceOnly

    /**
     Item data can
     only be accessed once the device has been unlocked after a restart.
     This is recommended for items that need to be accessible by background
     applications. Items with this attribute will never migrate to a new
     device, so after a backup is restored to a new device these items will
     be missing.
     */
    case afterFirstUnlockThisDeviceOnly

    /**
     Item data can always
     be accessed regardless of the lock state of the device. This option
     is not recommended for anything except system use. Items with this
     attribute will never migrate to a new device, so after a backup is
     restored to a new device, these items will be missing.
     */
    @available(macCatalyst, unavailable)
    case alwaysThisDeviceOnly
}
