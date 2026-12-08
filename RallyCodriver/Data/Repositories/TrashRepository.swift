// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

class TrashRepository: BaseFileRepository, TrashRepositoryProtocol {

    private let fileManager = FileManager.default
    @MainActor private var cloudManager = CloudManager.shared
    
    private let settingsTrashFolderName = Constants.trashSettingsFolder
    var settingsTrashUrl: URL {
        rootFolderURL.appending(path: settingsTrashFolderName)
    }

    @discardableResult
    func createTrashFolder() async throws -> Bool {
        guard (try await self.create(settingsTrashFolderName, at: nil)) != nil
        else { return false }
        return true
    }

    func getUrlTrashFolder() -> URL? {
        return settingsTrashUrl
    }

    func saveArchive(_ url: URL) async throws -> Bool {
        try await self.move(from: url, to: settingsTrashUrl)
    }

    func loadAllTrashArchives() async throws -> [URL]? {
        try await loadFolder(settingsTrashUrl)
    }

    func deleteTrashFolder() async throws -> Bool {
        guard (try await self.delete(settingsTrashUrl)) != false
        else { return false }
        return true
    }
    
    func moveToTrash(from sourceURL: URL, to destinationURL: URL) async throws -> Bool {
        do {
            // Check if the new path is available
            let relativePath = try await cloudManager.relativeCloudPath(destinationURL)
            guard try await !cloudManager.exists(at: relativePath) else {
                throw ArchivesError.archiveAlreadyExists
            }
            
            let relativeSourcePath = try await cloudManager.relativeCloudPath(sourceURL)
            if (isDirectory(sourceURL)) {
                try await cloudManager.moveFolder(from: relativeSourcePath, to: relativePath)
            }
            else {
                try await cloudManager.move(from: relativeSourcePath, to: relativePath)
            }
            
            return true
        } catch {
            print("Error move archive to trash: \(error)")
            return false
        }
    }

    func moveFromTrash(from sourceURL: URL, to destinationURL: URL) async throws -> Bool {
        do {
            let destinationPath = destinationURL.path
            
            // Check if the new path is available
            let relativePath = try await cloudManager.relativeCloudPath(destinationURL)
            guard try await !cloudManager.exists(at: relativePath) else {
                throw ArchivesError.archiveAlreadyExists
            }
            
            let relativeFolderPath = try await cloudManager.relativeCloudPath(destinationURL.deletingLastPathComponent())
            try await cloudManager.createFolder(at: relativeFolderPath)
            
            let relativeSourcePath = try await cloudManager.relativeCloudPath(sourceURL)
            if (isDirectory(sourceURL)) {
                try await cloudManager.moveFolder(from: relativeSourcePath, to: relativePath)
            }
            else {
                try await cloudManager.move(from: relativeSourcePath, to: relativePath)
            }
            
            try await cloudManager.modifyAttributes(of: relativePath) { attributes in
                attributes.isHidden = false
            }
            
            return true
        } catch {
            print("Error move archive to trash: \(error)")
            return false
        }
    }
}
