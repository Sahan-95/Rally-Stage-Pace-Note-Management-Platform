// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol SaveDocumentUseCaseProtocol {
    func save(for document: DocumentData) async -> Result<DocumentData, SaveDocumentError>?
}

enum SaveDocumentError: Error {
    case documentAlreadyExists
    case otherError(Error)
}

final class SaveDocumentUseCase: SaveDocumentUseCaseProtocol {
    @Injected private var documentRepository: DocumentRepositoryProtocol

    func save(for document: DocumentData) async -> Result<DocumentData, SaveDocumentError>? {
        do {
            return .success(try await documentRepository.saveDocument(document))
        } catch DocumentError.documentAlreadyExists {
            return .failure(.documentAlreadyExists)
        } catch let error {
            return .failure(.otherError(error))
        }
    }
}
