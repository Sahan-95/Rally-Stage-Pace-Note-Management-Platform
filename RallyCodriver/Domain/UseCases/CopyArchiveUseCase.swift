// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol CopyArchiveUseCaseProtocol {
    func copy(from source: URL, to destination: URL, overwrite: Bool) async -> Result<Bool, CopyArchiveError>?
}

enum CopyArchiveError: Error {
    case archiveAlreadyExists
    case otherError(Error)
}

final class CopyArchiveUseCase: CopyArchiveUseCaseProtocol {
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol

    func copy(from source: URL, to destination: URL, overwrite: Bool = false) async -> Result<Bool, CopyArchiveError>? {
        do {
            let result = try await baseFileRepository.copy(from: source, to: destination, addingDuplicates: false, overwrite:overwrite)
            switch result {
                case true:
                    return .success(true)
                case false:
                    return .failure(CopyArchiveError.archiveAlreadyExists)
            }
        } catch ArchivesError.archiveAlreadyExists {
            return .failure(.archiveAlreadyExists)
        } catch let error {
            return .failure(.otherError(error))
        }
    }
}
