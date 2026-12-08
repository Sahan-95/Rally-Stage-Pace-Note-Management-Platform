// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol MoveArchiveUseCaseProtocol {
    func move(from source: URL, to destination: URL, overwrite: Bool) async -> Result<Bool, MoveArchiveError>?
}

enum MoveArchiveError: Error {
    case archiveAlreadyExists
    case otherError(Error)
}

final class MoveArchiveUseCase: MoveArchiveUseCaseProtocol {
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol

    func move(from source: URL, to destination: URL, overwrite: Bool = false) async -> Result<Bool, MoveArchiveError>? {
        do {
            let result = try await baseFileRepository.move(from: source, to: destination, overwrite: overwrite)
            switch result {
                case true:
                    return .success(true)
                case false:
                    return .failure(MoveArchiveError.archiveAlreadyExists)
            }
        } catch ArchivesError.archiveAlreadyExists {
            return .failure(.archiveAlreadyExists)
        } catch let error {
            return .failure(.otherError(error))
        }
    }
}
