// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum SettingsError: Error {
    case invalidData
    case saveError
    case settingsAlreadyExists
}

class SettingsRepository: BaseFileRepository, SettingsRepositoryProtocol {
    private let settingsFolderName = Constants.settingsFolder
    private let fileExtension = ".\(FileType.rcs.rawValue)"
    private var settingsUrl: URL {
        rootFolderURL.appending(path: settingsFolderName)
    }
    @MainActor private var cloudManager = CloudManager.shared
    
    func saveSetting(_ settingsData: SettingsData) async throws -> SettingsData {
        guard let settingsFolder = try? await self.create(settingsFolderName, at: nil),
              let data = try? jsonEncoder.encode(settingsData) else {
            throw SettingsError.invalidData
        }

        var fileUrl: URL
        if let settingsFileUrl = settingsData.fileUrl {
            fileUrl = settingsFileUrl
        } else if let filename = settingsData.filename {
            fileUrl = settingsFolder.appending(path: settingsFilename(from: filename))
        } else {
            fileUrl = settingsFolder.appending(path: settingsFilename(from: settingsData.name))
        }

        if let existingSettings = try? await loadSetting(fileUrl),
           (existingSettings.id != settingsData.id && !isDefaultSettings(existingSettings)) {
            throw SettingsError.settingsAlreadyExists
        }

        do {
            let relativePath = try await cloudManager.relativeCloudPath(fileUrl)
            try await cloudManager.save(data, at: relativePath)
            
            //try data.write(to: fileUrl, options: .atomic)
            return settingsData
        } catch {
            print("Error saving settings on file \(error)")
            throw SettingsError.saveError
        }
    }

    func loadAllSettingTemplates() async throws -> [URL]? {
        try await loadFolderWithHidden(settingsUrl)
    }
    
    func loadLocalSettingTemplates() -> [URL]? {
        return loadLocalFolderWithHidden(settingsUrl)
    }

    func loadAllSetting() async throws -> [SettingsData]? {
        do {
            let templates = try await loadAllSettingTemplates()
            return try templates?.compactMap { settingTemplate in
                let data = try Data(contentsOf: settingTemplate)
                var settings = try jsonDecoder.decode(SettingsData.self, from: data)
                settings.fileUrl = settingTemplate
                settings.filename = settingTemplate.deletingPathExtension().lastPathComponent

                if settings.version?.isEmpty == true {
                    settings.version = Versions.settings
                }
                return settings
            }
        } catch {
            print("Failed to load Settings file: \(error)")
            throw error
        }
    }
    
    func loadAllLocalSetting() throws -> [SettingsData]? {
        do {
            let templates = loadLocalSettingTemplates()
            return try templates?.compactMap { settingTemplate in
                let data = try Data(contentsOf: settingTemplate)
                var settings = try jsonDecoder.decode(SettingsData.self, from: data)
                settings.fileUrl = settingTemplate
                settings.filename = settingTemplate.deletingPathExtension().lastPathComponent

                if settings.version?.isEmpty == true {
                    settings.version = Versions.settings
                }
                return settings
            }
        } catch {
            print("Failed to load Settings file: \(error)")
            throw error
        }
    }

    func loadSetting(_ url: URL) async throws -> SettingsData? {
        guard "." + url.pathExtension == fileExtension else { return nil }

        do {
            let relativePath = try await cloudManager.relativeCloudPath(url)
            let data = try await cloudManager.load(at: relativePath)
            let absoluteURL = try await cloudManager.absoluteCloudPath(url)
            
            //let data = try Data(contentsOf: url)
            var settings = try jsonDecoder.decode(SettingsData.self, from: data)
            settings.fileUrl = absoluteURL
            settings.filename = absoluteURL.deletingPathExtension().lastPathComponent

            if settings.version?.isEmpty == true {
                settings.version = Versions.settings
            }
            return settings
        } catch {
            print("Failed to load Settings file: \(error)")
            throw error
        }
    }

    private func settingsFilename(from name: String) -> String {
        "\(name.lowercased().trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: " ", with: "_"))\(fileExtension)"
    }

    private func settingsCopyURL(from fileUrl: URL) -> URL {
        URL(filePath: fileUrl.deletingPathExtension().path.appending("_copy\(fileExtension)"))
    }

    func isDefaultSettings(_ settings: SettingsData) -> Bool {
        settings.name == Constants.settingsDefaultName &&
        settings.filename == Constants.settingsDefaultFilename
    }
}
