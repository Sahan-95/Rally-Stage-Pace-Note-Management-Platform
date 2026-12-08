// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import PencilKit
import SwiftUI

protocol SaveSettingsUseCaseProtocol {
    func saveDefaultSettings() async
    func save(for setting: SettingsData) async -> Result<SettingsData, SaveSettingsError>
}

enum SaveSettingsError: Error {
    case invalidData
    case saveError
    case archiveAlreadyExists
    case otherError(Error)
}

final class SaveSettingsUseCase: SaveSettingsUseCaseProtocol {
    @Injected private var getNotebookSettingsUseCase: GetNotebookSettingsUseCaseProtocol
    @Injected private var settingsRepository: SettingsRepositoryProtocol

    func saveDefaultSettings() async {
        await save(for: getNotebookSettingsUseCase.originalSettings)
    }

    @discardableResult
    func save(for settingsData: SettingsData) async -> Result<SettingsData, SaveSettingsError> {
        do {
            return .success(try await settingsRepository.saveSetting(settingsData))
        } catch SettingsError.settingsAlreadyExists {
            return .failure(.archiveAlreadyExists)
        } catch SettingsError.saveError {
            return .failure(.saveError)
        } catch SettingsError.invalidData {
            return .failure(.invalidData)
        } catch let error {
            return .failure(.otherError(error))
        }
    }
}
