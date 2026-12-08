// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol SaveRallyOnActionUseCaseProtocol {
    func save(_ rallyOnAction: RallyOnActionData?)
}

final class SaveRallyOnActionUseCase: SaveRallyOnActionUseCaseProtocol {
    @Injected private var userDefaultsProvider: UserDefaultsProviderProtocol

    func save(_ rallyOnAction: RallyOnActionData?) {
        userDefaultsProvider.set(rallyOnAction,
                                 for: .rallyOnAction)
    }
}
