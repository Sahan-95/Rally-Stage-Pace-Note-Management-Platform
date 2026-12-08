// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol DeleteSettingsUseCaseProtocol {
    func delete(settings: SettingsData) async -> Bool
    func delete(fileData: FileData) async -> Bool
}

final class DeleteSettingsUseCase: DeleteSettingsUseCaseProtocol {
    @Injected private var settingsRepository: SettingsRepositoryProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    func delete(settings: SettingsData) async -> Bool {
        guard let fileURL = settings.fileUrl else { return false }
        
        do {
            let updatedURL = getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: fileURL)
            return try await settingsRepository.delete(updatedURL)
        } catch {
            // TODO: MANAGE ERRORS
            return false
        }
    }

    func delete(fileData: FileData) async -> Bool {
        do {
            let updatedURL = getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: fileData.url)
            return try await settingsRepository.delete(updatedURL)
        } catch {
            // TODO: MANAGE ERRORS
            return false
        }
    }
}
