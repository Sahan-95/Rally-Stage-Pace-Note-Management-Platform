// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol DeleteArchiveUseCaseProtocol {
    func delete(archive: any ArchiveProtocol) async -> Bool
    func deleteAll(url: URL) async -> Bool
}

final class DeleteArchiveUseCase: DeleteArchiveUseCaseProtocol {
    @Injected private var archivesRepository: ArchivesRepositoryProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    func delete(archive: any ArchiveProtocol) async -> Bool {
        do {
            let updatedURL = getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: archive.url)
            return try await archivesRepository.delete(updatedURL)
        } catch {
            // TODO: MANAGE ERRORS
            return false
        }
    }
    
    func deleteAll(url: URL) async -> Bool {
        do {
            let updatedURL = getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: url)
            return try await archivesRepository.delete(updatedURL)
        } catch {
            return false
        }
    }
}
