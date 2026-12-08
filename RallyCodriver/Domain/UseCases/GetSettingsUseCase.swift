// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol GetSettingsUseCaseProtocol {
    func allSettingsData() async -> [SettingsData]?
    func allSettingsTemplate() async -> [FileData]?
    func getDefaultSettings() async -> SettingsData?
    func settings(for url: URL) async -> SettingsData?
    func isDefaultSettings(_ settings: SettingsData) -> Bool
    func saveFavoriteSettings(filename: String)
    func getFavoriteSetting() -> String?
    func deleteFavoriteSetting()
    func localSettingsData() -> [SettingsData]?
}

final class GetSettingsUseCase: GetSettingsUseCaseProtocol {
    @Injected private var settingsRepository: SettingsRepositoryProtocol
    @Injected private var archivesRepository: ArchivesRepositoryProtocol
    @Injected private var userDefaultsProvider: UserDefaultsProviderProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    func allSettingsData() async -> [SettingsData]? {
        do {
            let allSettings = try await settingsRepository.loadAllSetting()
            return sorted(allSettings)
        } catch {
            return nil
        }
    }
    
    func localSettingsData() -> [SettingsData]? {
        do {
            let allSettings = try settingsRepository.loadAllLocalSetting()
            return sorted(allSettings)
        } catch {
            return nil
        }
    }

    func allSettingsTemplate() async -> [FileData]? {
        do {
            let rootFolder = try await settingsRepository.loadAllSettingTemplates()
            return sorted(rootFolder?.compactMap {
                map(url: $0)
            })
        } catch {
            return nil
        }
    }

    func getDefaultSettings() async -> SettingsData? {
        do {
            return try await settingsRepository.loadAllSetting()?.first { isDefaultSettings($0) }
        } catch {
            return nil
        }
    }

    func settings(for url: URL) async -> SettingsData? {
        do {
            let updatedURL = getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: url)
            return try await settingsRepository.loadSetting(updatedURL)
        } catch {
            return nil
        }
    }

    func isDefaultSettings(_ settings: SettingsData) -> Bool {
        settings.name == Constants.settingsDefaultName &&
        settings.filename == Constants.settingsDefaultFilename
    }
    
    private func map(url: URL) -> FileData? {
        let updatedURL = getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: url)
        let archiveType: ArchiveType = archivesRepository.isDirectory(updatedURL) ? .folder : .file

        switch archiveType {
            case .folder: return nil
            case .file: return mapToFile(url: updatedURL,
                                         archiveType: archiveType)
        }
    }
    
    private func mapToFile(url: URL, archiveType: ArchiveType) -> FileData? {
        guard let settingsFileType = mapFileType(url: url) else { return nil }

        return FileData(
            creationDate: url.creationDate,
            modificationDate: url.modificationDate,
            name: url.deletingPathExtension().lastPathComponent,
            url: url,
            type: archiveType,
            fileType: settingsFileType
        )
    }
    
    private func mapFileType(url: URL) -> FileType? {
        switch url.pathExtension {
            case FileType.rcs.rawValue: return .rcs
            default: return nil
        }
    }
    
    private func sorted(_ archives: [FileData]?) -> [FileData] {
        archives?.sorted { lhs, rhs in
            if lhs.type != rhs.type {
                return lhs.type < rhs.type
            }

            if lhs.nameWithoutExtension.compare(Constants.settingsDefaultFilename) == .orderedSame {
                return true
            } else if rhs.nameWithoutExtension.compare(Constants.settingsDefaultFilename) == .orderedSame {
                return false
            }

            return lhs.name.alphanumericCompare(rhs.name) == .orderedAscending
        } ?? []
    }

    private func sorted(_ settingsData: [SettingsData]?) -> [SettingsData] {
        settingsData?.sorted {
            if isDefaultSettings($0) {
                return true
            } else if isDefaultSettings($1) {
                return false
            } else {
                return $0.name.compare($1.name) == .orderedAscending
            }
        } ?? []
    }
    
    func saveFavoriteSettings(filename: String) {
        userDefaultsProvider.set(filename,
                                 for: .favoriteSetting)
    }
    
    func getFavoriteSetting() -> String? {
        userDefaultsProvider.get(for: .favoriteSetting)
    }

    func deleteFavoriteSetting() {
        userDefaultsProvider.removeValue(for: .favoriteSetting)
    }
}
