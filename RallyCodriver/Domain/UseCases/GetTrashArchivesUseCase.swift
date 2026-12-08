// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI

protocol GetTrashArchivesUseCaseProtocol {
    func getTrashArchives() async -> [TrashArchive]?
    func getTrashFolder() -> URL?
}

final class GetTrashArchivesUseCase: GetTrashArchivesUseCaseProtocol {
    @Injected private var userDefaultsProvider: UserDefaultsProviderProtocol
    @Injected private var getRootFoldersUseCase: GetRootFoldersUseCaseProtocol
    @Injected private var trashRepository: TrashRepositoryProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol
    @Injected private var deleteTrashUseCase: DeleteTrashUseCaseProtocol
    @Injected private var archivesRepository: ArchivesRepositoryProtocol
    
    func getTrashArchives() async -> [TrashArchive]? {
        var archivesTrash = [TrashArchive]()
        let archivesTrashFolders = await loadTrashArchives()

        // Load trash files from UserDefaults
        if let trashArchives: [TrashArchive] = userDefaultsProvider.get(for: .trashArchives) {
            for trashArchive in trashArchives {
                if archivesTrashFolders.contains(where: {
                    $0.url.lastPathComponent.caseInsensitiveCompare(trashArchive.trashName) == .orderedSame &&
                    getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: $0.url).deletingLastPathComponent() == getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: trashArchive.trashUrl).deletingLastPathComponent()
                }) {
                    archivesTrash.append(
                        .init(
                            originalUrl: getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: trashArchive.originalUrl),
                            trashUrl: getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: trashArchive.trashUrl),
                            dateDeleted: trashArchive.dateDeleted,
                            type: trashArchive.type,
                            fileType: trashArchive.fileType
                        )
                    )
                } else {
                    // If trash folder doesn't exists remove from userDefaults
                    deleteTrashUseCase.delete(by: trashArchive.trashUrl)
                }
            }
        }

        return archivesTrash.sorted {
            $0.dateDeleted.toDate()?.compare($1.dateDeleted.toDate() ?? Date()) == .orderedDescending
        }
    }
    
    func getTrashFolder() -> URL? {
        trashRepository.getUrlTrashFolder()
    }

    // MARK: - Private functions -
    private func loadTrashArchives() async -> [any ArchiveProtocol] {
        guard let urlTrashFolder = getTrashFolder() else { return [] }
        let archives = await getRootFoldersUseCase.loadFolderWithHidden(urlTrashFolder)

        return archives ?? []
    }
}
