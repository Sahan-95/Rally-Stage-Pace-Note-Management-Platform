// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import KeychainAccess

// MARK: - DATA SOURCES
func injectDataSources(into container: ContainerType) {
    container.register { _ -> JsonDataSourceProtocol in
        JsonDataSource()
    }

    container.register(with: .strong) { _ -> SecureDataSourceProtocol in
        Keychain()
    }
    
    container.register(with: .strong) { _ -> UserDefaultsDataSourceProtocol in
        NSUbiquitousKeyValueStore.default
    }
    
    container.register(with: .strong) { _ -> ImageDataSourceProtocol in
        ImageDataSource()
    }
}
