// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum RestoreTrashArchivesError: Error {
    case moveError
    case deleteError
}

protocol RestoreTrashArchivesUseCaseProtocol {
    func restoreArchive(from trashUrl: URL, to originalUrl: URL) async -> Result<Bool, RestoreTrashArchivesError>
}

final class RestoreTrashArchivesUseCase: RestoreTrashArchivesUseCaseProtocol {
    @Injected private var trashRepository: TrashRepositoryProtocol
    @Injected private var deleteTrashUseCase: DeleteTrashUseCaseProtocol

    func restoreArchive(from trashUrl: URL, to originalUrl: URL) async -> Result<Bool, RestoreTrashArchivesError> {
        do {
            if try await trashRepository.moveFromTrash(from: trashUrl,
                                                       to: originalUrl) {
                switch deleteTrashUseCase.delete(by: trashUrl) {
                    case .success(let resultDelete):
                        return .success(resultDelete)
                    default:
                        return .failure(.deleteError)
                }
            } else {
                return .failure(.moveError)
            }
        } catch {
            return .failure(.moveError)
        }
    }
}
