// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol GetDocumentDataUseCaseProtocol {
    func document(for url: URL) async -> DocumentData?
}

final class GetDocumentDataUseCase: GetDocumentDataUseCaseProtocol {
    @Injected private var documentRepository: DocumentRepositoryProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    func document(for url: URL) async -> DocumentData? {
        do {
            return try await documentRepository.loadDocument(getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: url))
        } catch {
            // TODO: Manage exceptions
            return nil
        }
    }
}
