// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol LoadRallyOnActionUseCaseProtocol {
    func existsRallyOnAction() async -> Bool
    func loadRallyOnAction() -> RallyOnActionData?
}

final class LoadRallyOnActionUseCase: LoadRallyOnActionUseCaseProtocol {
    @Injected private var userDefaultsProvider: UserDefaultsProviderProtocol
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    func existsRallyOnAction() async -> Bool {
        let rallyOnAction: RallyOnActionData? = userDefaultsProvider.get(for: .rallyOnAction)
        if let url = rallyOnAction?.folderUrl {
            let updatedURL = getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: url)
            return (try? await baseFileRepository.loadFolder(updatedURL, withSubdirectories: false)?.isNotEmpty) == true
        } else {
            return false
        }
    }

    func loadRallyOnAction() -> RallyOnActionData? {
        userDefaultsProvider.get(for: .rallyOnAction)
    }

    func updateRallyOnAction() -> RallyOnActionData? {
        userDefaultsProvider.get(for: .rallyOnAction)
    }
}
