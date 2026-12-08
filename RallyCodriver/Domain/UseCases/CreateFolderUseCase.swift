// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol CreateFolderUseCaseProtocol {
    func createRootFolders() async
    func createRallyRootFolders(_ url: URL) async
    func create(folder: String, at url: URL?) async -> FolderData?
    func createPersonal(folder: String, at url: URL?) async -> FolderData?
}

final class CreateFolderUseCase: CreateFolderUseCaseProtocol {
    @Injected private var archivesRepository: ArchivesRepositoryProtocol

    func createRootFolders() async {
        do {
            try await archivesRepository.createRootFolders()
        } catch {
            // TODO: Manage exceptions
        }
    }

    func createRallyRootFolders(_ url: URL) async {
        do {
            try await archivesRepository.createRallyDefaultFolders(url)
        } catch {
            // TODO: Manage exceptions
        }
    }

    func create(folder: String, at url: URL? = nil) async -> FolderData? {
        do {
            guard let folderURL = try await archivesRepository.create(folder, 
                                                                      at: url ?? archivesRepository.rootCodriverFolderURL) else { return nil }
            return FolderData(creationDate: .now,
                              modificationDate: .now,
                              name: folder,
                              url: folderURL,
                              type: .folder)
        } catch {
            // TODO: Manage exceptions
            return nil
        }
    }

    func createPersonal(folder: String, at url: URL? = nil) async -> FolderData? {
        do {
            guard let folderURL = try await archivesRepository.createPersonal(folder,
                                                                              at: url ?? archivesRepository.rootPersonalDocumentFolderURL) else { return nil }
            return FolderData(creationDate: .now,
                              modificationDate: .now,
                              name: folder,
                              url: folderURL,
                              type: .folder)
        } catch {
            // TODO: Manage exceptions
            return nil
        }
    }
}
