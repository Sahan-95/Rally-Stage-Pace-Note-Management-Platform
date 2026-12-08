// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol SendToTrashUseCaseProtocol {
    func deleteArchiveMoveToTrash(_ url: URL, name: String, type: ArchiveType) async -> Result<Bool, SendToTrashUseCaseError>?
}

enum SendToTrashUseCaseError: Error {
    case archiveNotFound
    case archiveNotMoved
    case archiveNotSaved
    case otherError(Error)
}

final class SendToTrashUseCase: SendToTrashUseCaseProtocol {
    @Injected private var userDefaultsProvider: UserDefaultsProviderProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol
    @Injected private var trashRepository: TrashRepositoryProtocol
    @Injected private var activeFileUseCase: ActiveFileUseCaseProtocol
    @Injected private var loadRallyOnActionUseCase: LoadRallyOnActionUseCaseProtocol
    @Injected private var saveRallyOnActionUseCase: SaveRallyOnActionUseCaseProtocol

    @MainActor private var cloudManager = CloudManager.shared
    
    func deleteArchiveMoveToTrash(_ url: URL, name: String, type: ArchiveType) async -> Result<Bool, SendToTrashUseCaseError>? {
        guard let urlTrashFolder = trashRepository.getUrlTrashFolder() else {
            return .failure(.archiveNotFound)
        }

        var urlTrashArchive = urlTrashFolder
        switch type {
            case .file:
                urlTrashArchive = deleteFileUrl(from: url,
                                                urlTrashFolder: urlTrashArchive)

            case .folder:
                urlTrashArchive = deleteFolderUrl(from: url,
                                                  urlTrashFolder: urlTrashArchive)
        }

        do {
            let resultMoveToTrash = try await trashRepository.moveToTrash(
                from: url,
                to: urlTrashArchive
            )

            let abosluteURL = try await cloudManager.absoluteCloudPath(url)
            let abosluteTrashURL = try await cloudManager.absoluteCloudPath(urlTrashArchive)
            
            if resultMoveToTrash {
                save(
                    TrashArchive(
                        originalUrl: abosluteURL,
                        trashUrl: abosluteTrashURL,
                        dateDeleted: Date().formattedLongDate,
                        type: type,
                        fileType: FileType(rawValue: url.pathExtension)
                    )
                )

                switch type {
                    case .file:
                        // Delete Active Archive if exists
                        activeFileUseCase.delete(url)

                    case .folder:
                        deleteActiveArchivesIfNeeded(urlFolder: url)
                        await deleteRallyOnActionIfNeeded(urlFolder: url)
                }

                return .success(true)
            } else {
                return .failure(.archiveNotMoved)
            }
        } catch {
            return .failure(.archiveNotMoved)
        }
    }

    // MARK: - Private functions -
    private func deleteFileUrl(from url: URL, urlTrashFolder: URL) -> URL {
        var deleteFileName = url.deletingPathExtension().lastPathComponent

        if exists(urlTrashFolder.appending(path: url.lastPathComponent), .file) {
            deleteFileName = "\(deleteFileName) - \(Date().formattedLongDate)"
        }

        return urlTrashFolder.appending(path: "\(deleteFileName).\(url.pathExtension)")
    }

    private func deleteFolderUrl(from url: URL, urlTrashFolder: URL) -> URL {
        var deleteFolderName = url.lastPathComponent

        if exists(urlTrashFolder.appending(path: deleteFolderName), .folder) {
            deleteFolderName = "\(deleteFolderName) - \(Date().formattedLongDate)"
        }

        return urlTrashFolder.appending(path: "\(deleteFolderName)")
    }

    private func save(_ trashArchive: TrashArchive) {
        var decodedArray: [TrashArchive]

        if let existingData: [TrashArchive] = userDefaultsProvider.get(for: .trashArchives) {
            decodedArray = existingData
        } else {
            decodedArray = []
        }

        if !decodedArray.contains(where: {
            $0.trashUrl.lastPathComponent.caseInsensitiveCompare(trashArchive.trashName) == .orderedSame &&
            $0.trashUrl.deletingLastPathComponent() == trashArchive.trashUrl.deletingLastPathComponent()
        }) {
            decodedArray.append(trashArchive)
            userDefaultsProvider.set(decodedArray, for: .trashArchives)
        }
    }

    private func exists(_ trashUrl: URL, _ type: ArchiveType) -> Bool {
        guard let decodedArray: [TrashArchive] = userDefaultsProvider.get(for: .trashArchives) else {
            return false
        }

        return decodedArray.contains {
            $0.trashUrl.lastPathComponent.caseInsensitiveCompare(trashUrl.lastPathComponent) == .orderedSame
        }
    }

    private func deleteActiveArchivesIfNeeded(urlFolder: URL) {
        if case .success(let activeFiles) = activeFileUseCase.load() {
            for activeFile in activeFiles {
                if isContains(activeFile.folderUrl,
                              in: urlFolder) {
                    activeFileUseCase.delete(activeFile.folderUrl)
                }
            }
        }
    }

    private func deleteRallyOnActionIfNeeded(urlFolder: URL) async {
        guard let rallyOnAction = loadRallyOnActionUseCase.loadRallyOnAction(),
              let rallyOnActionURL = rallyOnAction.folderUrl else { return }

        if isContains(rallyOnActionURL,
                      in: urlFolder) {
            saveRallyOnActionUseCase.save(nil)
        }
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
