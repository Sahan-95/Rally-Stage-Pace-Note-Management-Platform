// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

class ArchivesRepository: BaseFileRepository, ArchivesRepositoryProtocol {
    @Injected private var getFirstRunUseCase: GetFirstRunUseCaseProtocol
    @Injected private var getSettingsUseCase: GetSettingsUseCaseProtocol
    @Injected private var saveSettingsUseCase: SaveSettingsUseCaseProtocol
    @Injected private var saveCodriverProfileUseCase: SaveCodriverProfileUseCaseProtocol
    @Injected private var saveRallyOnActionUseCase: SaveRallyOnActionUseCaseProtocol
    @Injected private var activeFileUseCase: ActiveFileUseCaseProtocol
    @Injected private var getRootFoldersUseCase: GetRootFoldersUseCaseProtocol
    
    private let fileManager = FileManager.default
    @MainActor private var cloudManager = CloudManager.shared
    
    func createRootFolders() async throws {
        
        // Creat App root folder for rallies documents
        let _ = try await create(nil,
                                 at: rootCodriverFolderURL)
        
        // Creat App personal root folders
        guard let personalFolderURL = try await createPersonal(nil,
                                                               at: nil) else {
            return
        }
        
        // Si es una nueva instalación y aun no se han creado las carpetas personales
        if !UserDefaults.standard.bool(forKey: UserDefaultsKey.launchedBefore.rawValue) {
            try await initFirstLaunched(personalFolderURL)
        }
        // Si es una actualización de versión y aun no se han copiado carpetas personales al cloud
        else if !UserDefaults.standard.bool(forKey: UserDefaultsKey.updatedToLastVersion.rawValue) {
            try await updatedToLastVersion()
        }
    }
    
    func createRallyDefaultFolders(_ url: URL) async throws {
        let _ = try await create(.rallyFolderRoadbooks, at: url)
        let _ = try await create(.rallyFolderPacenotes, at: url)
        let _ = try await create(.rallyFolderNotice, at: url)
    }

    func loadRootFolder() async throws -> [URL]? {
        do {
            let relativePath = try await cloudManager.relativeCloudPath(rootCodriverFolderURL)
            return try await cloudManager.loadFolder(at: relativePath,
                                                     includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                     options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants])
        } catch {
            throw error
        }
    }

    func loadRootPersonalFolder() async throws -> [URL]? {
        do {
            let relativePath = try await cloudManager.relativeCloudPath(rootPersonalDocumentFolderURL)
            return try await cloudManager.loadFolder(at: relativePath,
                                                     includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                     options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants])
        } catch {
            throw error
        }
    }
        
    private func initFirstLaunched(_ url: URL) async throws {

        let _ = try await createPersonal(.personalDocsFolderCodriver, at: url)
        let _ = try await createPersonal(.personalDocsFolderDriver, at: url)
        let _ = try await createPersonal(.personalDocsFolderCar, at: url)
        let _ = try await createPersonal(.personalDocsFolderCalendar, at: url)
        let _ = try await createPersonal(.personalDocsFolderRegulations, at: url)
        
        UserDefaults.standard.set(true, forKey: UserDefaultsKey.launchedBefore.rawValue)
        UserDefaults.standard.set(true, forKey: UserDefaultsKey.updatedToLastVersion.rawValue)
    }
    
    private func updatedToLastVersion() async throws { // aqui

        // Documentos activos
        if let activeArchivesData = UserDefaults.standard.data(forKey: UserDefaultsKey.activeArchives.rawValue) {
            var activeArchives = try jsonDecoder.decode([ActiveArchive].self, from: activeArchivesData)
            if !activeArchives.isEmpty {
                for activeArchive in activeArchives {
                    let result = await self.activeFileUseCase.save(activeArchive)
                    switch result {
                    case .success(_):
                        print("Successfully saved Active Archives")
                    case .failure(_):
                        print("Failed to saved Active Archives")
                    }
                }
            }
        }
        
        // Rally seleccionado
        if let rallyData = UserDefaults.standard.data(forKey: UserDefaultsKey.rallyOnAction.rawValue) {
            var rally = try jsonDecoder.decode(RallyOnActionData.self, from: rallyData)
            self.saveRallyOnActionUseCase.save(rally)
        }
        
        // Config templates
        let templates = self.getSettingsUseCase.localSettingsData() ?? []
        if !templates.isEmpty {
            for template in templates {
                let result = await self.saveSettingsUseCase.save(for: template)
                switch result {
                case .success(_):
                    print("Successfully saved template")
                case .failure(_):
                    print("Failed to save template")
                }
            }
        }
        
        // Profile data
        if let profileData = UserDefaults.standard.data(forKey: UserDefaultsKey.codriverProfile.rawValue) {
            var profile = try jsonDecoder.decode(CodriverProfileData.self, from: profileData)
            await self.saveCodriverProfileUseCase.save(profile)
        }
        
        // Documentos personales
        let personalLocalFolder = loadLocalFolderWithHidden(rootPersonalDocumentFolderURL) ?? []
        if !personalLocalFolder.isEmpty {
            for archive in personalLocalFolder {
                let success = try await copy(local: archive, to: archive)
                if success {
                    print("Successfully copied \(archive)")
                } else {
                    print("Failed to copy \(archive)")
                }
            }
        }
        
        UserDefaults.standard.set(true, forKey: UserDefaultsKey.updatedToLastVersion.rawValue)
    }
}
