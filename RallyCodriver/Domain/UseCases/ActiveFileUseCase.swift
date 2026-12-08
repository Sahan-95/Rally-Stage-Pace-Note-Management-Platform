// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum SaveActiveArchiveError: Error {
    case fileAlreadyExists
    case errorLoadingData
    case encodingDecodingError
    case fileNotFound
    case otherError(Error)
}

protocol ActiveFileUseCaseProtocol {
    func existActiveDocument(_ url: URL) -> Result<Bool, SaveActiveArchiveError>
    func save(_ rallyOnAction: ActiveArchive) async -> Result<Bool, SaveActiveArchiveError>
    func load() -> Result<[ActiveArchive], SaveActiveArchiveError>
    func loadByUrl(_ url: URL) -> Result<ActiveArchive, SaveActiveArchiveError>
    @discardableResult
    func updatePdfPage(_ url: URL, _ page: Int) -> Result<Bool, SaveActiveArchiveError>
    @discardableResult
    func update(_ activeArchiveURL: URL, with url: URL) -> Result<Bool, SaveActiveArchiveError>
    func deleteAll()
    @discardableResult
    func delete(_ url: URL) -> Result<Bool, SaveActiveArchiveError>
}

final class ActiveFileUseCase: ActiveFileUseCaseProtocol {
    @Injected private var userDefaultsProvider: UserDefaultsProviderProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    func existActiveDocument(_ url: URL) -> Result<Bool, SaveActiveArchiveError> {
        var decodedArray: [ActiveArchive]
        if let existingData: [ActiveArchive] = userDefaultsProvider.get(for: .activeArchives) {
            decodedArray = existingData
        } else {
            return .failure(.fileNotFound)
        }

        // Compare only navigationStack URL: Codriver/Year/Championship/Rally...
        if decodedArray.contains(where: {
            getArchiveNavigationStackUseCase.navigationRootStack(for: $0.folderUrl) == getArchiveNavigationStackUseCase.navigationRootStack(for: url)
        }) {
            return .success(true)
        } else {
            return .failure(.fileNotFound)
        }
    }
    
    func save(_ activeArchive: ActiveArchive) -> Result<Bool, SaveActiveArchiveError> {
        var decodedArray: [ActiveArchive]

        if let existingData: [ActiveArchive] = userDefaultsProvider.get(for: .activeArchives) {
            decodedArray = existingData
        } else {
            decodedArray = []
        }

        if !decodedArray.contains(where: { $0.id == activeArchive.id }) {
            decodedArray.append(activeArchive)
            userDefaultsProvider.set(decodedArray, for: .activeArchives)
            return .success(true)
        } else {
            return .failure(.fileAlreadyExists)
        }
    }
    
    func load() -> Result<[ActiveArchive], SaveActiveArchiveError> {
        if let decodedData: [ActiveArchive] = userDefaultsProvider.get(for: .activeArchives) {
            return .success(decodedData)
        } else {
            return .failure(.errorLoadingData)
        }
    }
    
    func loadByUrl(_ url: URL) -> Result<ActiveArchive, SaveActiveArchiveError> {
        guard let decodedArray: [ActiveArchive] = userDefaultsProvider.get(for: .activeArchives) else {
            return .failure(.errorLoadingData)
        }

        if let activeArchive = decodedArray.first(where: { getArchiveNavigationStackUseCase.navigationRootStack(for: $0.folderUrl) == getArchiveNavigationStackUseCase.navigationRootStack(for: url) }) {
            return .success(activeArchive)
        } else {
            return .failure(.fileNotFound)
        }
    }

    func update(_ activeArchiveURL: URL, with url: URL) -> Result<Bool, SaveActiveArchiveError> {
        guard let decodedArray: [ActiveArchive] = userDefaultsProvider.get(for: .activeArchives) else {
            return .failure(.errorLoadingData)
        }

        let previousUrlStack = getArchiveNavigationStackUseCase.navigationStack(for: activeArchiveURL)
        let updatedUrlStack = getArchiveNavigationStackUseCase.navigationStack(for: url)

        decodedArray.forEach { activeArchive in
            if isContains(activeArchive.folderUrl, in: activeArchiveURL) {
                delete(activeArchive.folderUrl)

                let updatedActiveArchiveURL = activeArchive.folderUrl.path.replacingOccurrences(of: previousUrlStack,
                                                                                                with: updatedUrlStack)

                let _ = save(
                    .init(id: activeArchive.id,
                          folderUrl: URL(fileURLWithPath: updatedActiveArchiveURL),
                          date: activeArchive.date, 
                          stageNum: nil,
                          type: activeArchive.type,
                          numPage: activeArchive.numPage)
                )
            }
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

    @discardableResult
    func updatePdfPage(_ url: URL, _ page: Int) -> Result<Bool, SaveActiveArchiveError> {
        guard var decodedArray: [ActiveArchive] = userDefaultsProvider.get(for: .activeArchives) else {
            return .failure(.errorLoadingData)
        }

        if let index = decodedArray.firstIndex(where: { getArchiveNavigationStackUseCase.navigationRootStack(for: $0.folderUrl) == getArchiveNavigationStackUseCase.navigationRootStack(for: url) }) {
            decodedArray[index].numPage = page
            userDefaultsProvider.set(decodedArray, for: .activeArchives)
            return .success(true)
        } else {
            return .failure(.fileNotFound)
        }
    }

    
    func deleteAll() {
        userDefaultsProvider.removeValue(for: UserDefaultsKey.activeArchives)
    }

    @discardableResult
    func delete(_ url: URL) -> Result<Bool, SaveActiveArchiveError> {
        if var decodedArray: [ActiveArchive] = userDefaultsProvider.get(for: .activeArchives) {
            if let index = decodedArray.firstIndex(where: { getArchiveNavigationStackUseCase.navigationRootStack(for: $0.folderUrl) == getArchiveNavigationStackUseCase.navigationRootStack(for: url) }) {
                decodedArray.remove(at: index)
                userDefaultsProvider.set(decodedArray, for: .activeArchives)
                return .success(true)
            } else {
                return .failure(.fileNotFound)
            }
        } else {
            return .failure(.errorLoadingData)
        }
    }
}
