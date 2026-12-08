// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum UpdateRallyOnActionError: Error {
    case errorLoadingData
    case fileNotFound
    case otherError(Error)
}

protocol UpdateRallyOnActionUseCaseProtocol {
    @discardableResult
    func update(_ previousURL: URL, with updatedURL: URL) -> Result<Bool, UpdateRallyOnActionError>
}

final class UpdateRallyOnActionUseCase: UpdateRallyOnActionUseCaseProtocol {
    @Injected private var loadRallyOnActionUseCase: LoadRallyOnActionUseCaseProtocol
    @Injected private var saveRallyOnActionUseCase: SaveRallyOnActionUseCaseProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    func update(_ previousURL: URL, with updatedURL: URL) -> Result<Bool, UpdateRallyOnActionError> {
        guard let rallyOnAction = loadRallyOnActionUseCase.loadRallyOnAction() else {
            return .failure(.errorLoadingData)
        }

        let previousUrlStack = getArchiveNavigationStackUseCase.navigationStack(for: previousURL)
        let updatedUrlStack = getArchiveNavigationStackUseCase.navigationStack(for: updatedURL)

        if let rallyOnActionURL = rallyOnAction.folderUrl, isContains(rallyOnActionURL, in: previousURL) {
            let updatedRallyOnActionPath = rallyOnActionURL.path.replacingOccurrences(of: previousUrlStack,
                                                                                     with: updatedUrlStack)

            let updatedRallyOnActionURL = URL(filePath: updatedRallyOnActionPath)

            let rallyOnActionUrlStack = getArchiveNavigationStackUseCase.navigationStackComponentsNames(for: updatedRallyOnActionURL)

            guard let year = rallyOnActionUrlStack[safe: 0],
                  let championship = rallyOnActionUrlStack[safe: 1],
                  let rally = rallyOnActionUrlStack[safe: 2] else {
                return .failure(.errorLoadingData)
            }

            saveRallyOnActionUseCase.save(
                .init(
                    id: rallyOnAction.id,
                    folderUrl: updatedRallyOnActionURL,
                    date: year,
                    championship: championship,
                    rally: rally
                )
            )
        }

        return .success(true)
    }

    private func isContains(_ url: URL, in urlContainer: URL) -> Bool {
        let urlContainerStack = getArchiveNavigationStackUseCase.navigationStackComponentsNames(for: urlContainer)
        let urlStack = getArchiveNavigationStackUseCase.navigationStackComponentsNames(for: url)

        var indexContained = 0
        for url in urlContainerStack where indexContained < urlContainerStack.count {
            if url.caseInsensitiveCompare(urlStack[safe: indexContained] ?? "") == .orderedSame {
                indexContained += 1
            }
        }

        return indexContained == urlContainerStack.count
    }
}
