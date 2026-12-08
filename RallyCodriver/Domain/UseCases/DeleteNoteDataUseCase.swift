// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol DeleteDocumentUseCaseProtocol {
    func delete(document: DocumentData) async -> Bool
}

final class DeleteDocumentUseCase: DeleteDocumentUseCaseProtocol {
    @Injected private var archivesRepository: ArchivesRepositoryProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    func delete(document: DocumentData) async -> Bool {
        guard let fileURL = document.fileUrl else { return true }
        do {
            let updatedURL = getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: fileURL)
            return try await archivesRepository.delete(updatedURL)
        } catch {
            // TODO: MANAGE ERRORS
            return false
        }
    }
}
