// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol SettingsRepositoryProtocol {
    func saveSetting(_ settingsData: SettingsData) async throws -> SettingsData
    func loadAllSettingTemplates() async throws -> [URL]?
    func loadAllSetting() async throws -> [SettingsData]?
    func loadSetting(_ url: URL) async throws -> SettingsData?
    func delete(_ url: URL) async throws -> Bool
    func loadAllLocalSetting() throws -> [SettingsData]?
}
