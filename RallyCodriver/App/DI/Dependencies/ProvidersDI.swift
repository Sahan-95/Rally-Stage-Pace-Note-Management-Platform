// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

// MARK: - PROVIDERS
func injectProviders(into container: ContainerType) {
    container.register(with: .strong) { _ -> UserDefaultsProviderProtocol in
        UserDefaultsProvider()
    }

    container.register(with: .strong) { _ -> SecureStoreProviderProtocol in
        SecureStoreProvider()
    }

    container.register { _ -> ChronometerProviderProtocol in
        ChronometerProvider()
    }

    container.register { _ -> CurrentTimeProviderProtocol in
        CurrentTimeProvider()
    }

    container.register { _ -> LocationProviderProtocol in
        LocationProvider()
    }
}
