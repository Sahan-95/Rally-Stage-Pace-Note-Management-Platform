// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol RenameArchiveUseCaseProtocol {
    func rename(from source: URL, to name: String) async -> Result<String, RenameArchiveError>?
}

enum RenameArchiveError: Error {
    case archiveAlreadyExists
    case otherError(Error)
}

final class RenameArchiveUseCase: RenameArchiveUseCaseProtocol {
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol

    func rename(from source: URL, to name: String) async -> Result<String, RenameArchiveError>? {
        do {
            return .success(try await baseFileRepository.rename(from: source, to: name))
        } catch ArchivesError.archiveAlreadyExists {
            return .failure(.archiveAlreadyExists)
        } catch let error {
            return .failure(.otherError(error))
        }
    }
}
