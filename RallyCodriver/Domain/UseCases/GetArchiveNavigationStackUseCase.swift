// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol GetArchiveNavigationStackUseCaseProtocol {
    func navigationStackComponents(for url: URL) async -> [FolderData]
    func navigationStackComponentsNames(for url: URL) -> [String]
    func navigationRootStack(for url: URL) -> String
    func navigationStack(for url: URL) -> String
    func updatedFullNavigationStackURL(for url: URL) -> URL
}

final class GetArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol {
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol
    @Injected private var getRootFoldersUseCase: GetRootFoldersUseCaseProtocol

    // MARK: - Public functions -
    /**
        Get path split into a "navigation" folder stack from *url* from root app folder Rally Codriver or Personal Documents
     */
    func navigationStackComponents(for url: URL) async -> [FolderData] {
        await getNavigationStack(for: url)
    }

    /**
        Get path names split into a "navigation" folder stack from *url* from root app folder Rally Codriver or Personal Documents
     */
    func navigationStackComponentsNames(for url: URL) -> [String] {
        getNavigationStack(for: url)
    }

    /**
        Get path split into a "navigation" folder stack from *url* from root app folder
     */
    func navigationRootStack(for url: URL) -> String {
        getRootNavigationStack(for: url)
    }

    /**
        Get path split into a "navigation" folder stack from *url* from root app folder
     */
    func navigationStack(for url: URL) -> String {
        getNavigationStack(for: url)
    }

    /**
        Get updated url with current root app url
     */
    func updatedFullNavigationStackURL(for url: URL) -> URL {
        baseFileRepository.rootFolderURL.appending(components: getRootNavigationStack(for: url))
    }


    // MARK: - Private functions -
    private func getNavigationStack(for url: URL) async -> [FolderData] {
        let urlComponents = url.pathComponents

        if let indexOfDocuments = urlComponents.firstIndex(of: Constants.rootAppFolder),
           urlComponents.count > (indexOfDocuments + 2) {
            let navigationStackRootFolder = urlComponents[(indexOfDocuments + 1)]
            let navigationStackComponents = urlComponents[(indexOfDocuments + 2)...]

            var baseFolderURL = baseFileRepository.rootFolderURL.appending(path: navigationStackRootFolder)
            var navigationStackFolders: [FolderData] = []
            for pathComponent in navigationStackComponents {
                // Get folder for baseURL
                let folders = await getRootFoldersUseCase.loadFolder(baseFolderURL, withSubdirectories: false)

                // If it's a Folder append to navigationStackFolders list
                if let folder = folders?.first(where: { $0.name == pathComponent && $0.type == .folder }) as? FolderData {
                    navigationStackFolders.append(folder)
                }

                // Add last path component for next loadFolder
                baseFolderURL.append(path: pathComponent)
            }

            return navigationStackFolders
        } else {
            return []
        }
    }

    private func getNavigationStack(for url: URL) -> String {
        getNavigationStack(for: url).joined(separator: "/")
    }

    private func getNavigationStack(for url: URL) -> [String] {
        let urlComponents = url.pathComponents

        if let indexOfDocuments = urlComponents.firstIndex(of: Constants.rootAppFolder),
           urlComponents.count > (indexOfDocuments + 2) {
            return urlComponents[(indexOfDocuments + 2)...].map { $0 }
        } else {
            return []
        }
    }

    private func getRootNavigationStack(for url: URL) -> String {
        let urlComponents = url.pathComponents

        if let indexOfDocuments = urlComponents.firstIndex(of: Constants.rootAppFolder),
           urlComponents.count > (indexOfDocuments + 1) {
            return urlComponents[(indexOfDocuments + 1)...].joined(separator: "/")
        } else {
            return ""
        }
    }
}
