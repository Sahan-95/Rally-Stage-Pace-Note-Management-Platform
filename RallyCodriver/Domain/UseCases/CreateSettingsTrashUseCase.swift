// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol CreateSettingsTrashUseCaseProtocol {
    func createTrashFolder() async
}

enum SettingsTrashError: Error {
    case fileNotFound
    case folderNotCreate
    case invalidInput(message: String)
}

final class CreateSettingsTrashUseCase: CreateSettingsTrashUseCaseProtocol {
    @Injected private var trashRepository: TrashRepositoryProtocol

    func createTrashFolder() async {
        do {
            try await trashRepository.createTrashFolder()
        } catch {
            print("Error creating Trash root folder")
        }
    }
}
