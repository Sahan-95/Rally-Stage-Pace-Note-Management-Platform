// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol GetFirstRunUseCaseProtocol {
    var isFirstAppRun: Bool { get }
}

final class GetFirstRunUseCase: GetFirstRunUseCaseProtocol {
    @Injected private var userDefaultsProvider: UserDefaultsProviderProtocol
    
    var isFirstAppRun: Bool {
        let firstAppRun = !userDefaultsProvider.bool(for: .launchedBefore)
        updateAppLaunched()
        return firstAppRun
    }

    private func updateAppLaunched() {
        userDefaultsProvider.set(true, for: .launchedBefore)
    }
}
