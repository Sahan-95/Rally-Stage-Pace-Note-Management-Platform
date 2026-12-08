// Copyright ©2024 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import SwiftCloudDrive

extension RootRelativePath {
    static let rootCodriverFolder = Self(path: Constants.rootAppFolder + "/" + Constants.rootFolder)
    static let rootPersonalDocumentsFolder = Self(path: Constants.rootAppFolder + "/" + Constants.rootPersonalDocumentsFolder)
    static let rootError = Self(path: "//////")
}

@MainActor
class CloudManager: ObservableObject {
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol
    
    enum Error: Swift.Error {
        case cloudDriveNotSetup
        case failedToGenerateRelativeCloudPath
    }
    
    static let shared = CloudManager()
    
    public var drive: CloudDrive?

    private init() {
        Task {
            try await initializeDrive()
        }
    }
    
    private func initializeDrive() async throws {
        do {
            drive = try await CloudDrive()
            drive?.observer = self
        } catch {
            print("Error: \(error)")
        }
    }
    
    private func ensureDriveInitialized() async throws -> CloudDrive {
        if let drive = drive {
            return drive
        } else {
            try await initializeDrive()
            guard let drive = drive else {
                throw Error.cloudDriveNotSetup
            }
            return drive
        }
    }
        
    func getRootError() -> RootRelativePath {
        return .rootError
    }
    
    func createFolder(at url: RootRelativePath) async throws {
        let drive = try await ensureDriveInitialized()
        
        do {
            guard try await !drive.directoryExists(at: url) else { return }
            try await drive.createDirectory(at: url)
        } catch {
            throw error
        }
    }
    
    func loadFolder(at url: RootRelativePath,
                    includingPropertiesForKeys keys: [URLResourceKey]? = nil,
                    options mask: FileManager.DirectoryEnumerationOptions = []) async throws -> [URL]
    {
        let drive = try await ensureDriveInitialized()
        
        do {
            return try await drive.contentsOfDirectory(at: url, includingPropertiesForKeys: keys, options: mask)
        } catch {
            throw error
        }
    }
    
    func loadItemsFromFolder(at url: RootRelativePath,
                             includingPropertiesForKeys keys: [URLResourceKey]? = nil,
                             options mask: FileManager.DirectoryEnumerationOptions = []) async throws -> [URL]
    {
        let drive = try await ensureDriveInitialized()
        
        do {
            return try await drive.enumerationOfDirectory(at: url, includingPropertiesForKeys: keys, options: mask)
        } catch {
            throw error
        }
    }
    
    func load(at url: RootRelativePath) async throws -> Data {
        let drive = try await ensureDriveInitialized()
        
        do {
            return try await drive.readFile(at: url)
        } catch {
            throw error
        }
    }
    
    func save(_ data: Data, at url: RootRelativePath) async throws {
        let drive = try await ensureDriveInitialized()
        
        do {
            return try await drive.writeFile(with: data, at: url)
        } catch {
            throw error
        }
    }
    
    func deleteFolder(at url: RootRelativePath) async throws {
        let drive = try await ensureDriveInitialized()
        
        do {
            try await drive.removeDirectory(at: url)
        } catch {
            throw error
        }
    }
    
    func delete(at url: RootRelativePath) async throws {
        let drive = try await ensureDriveInitialized()
        
        do {
            try await drive.removeFile(at: url)
        } catch {
            throw error
        }
    }
    
    func existsFolder(at url: RootRelativePath) async throws -> Bool {
        let drive = try await ensureDriveInitialized()
        
        do {
            return try await drive.directoryExists(at: url)
        } catch {
            throw error
        }
    }
    
    func exists(at url: RootRelativePath) async throws -> Bool {
        let drive = try await ensureDriveInitialized()
        
        do {
            return try await drive.fileExists(at: url)
        } catch {
            throw error
        }
    }
    
    func moveFolder(from source: RootRelativePath, to destination: RootRelativePath) async throws {
        let drive = try await ensureDriveInitialized()
        
        do {
            try await drive.copy(from: source, to: destination)
            try await drive.removeDirectory(at: source)
        } catch {
            throw error
        }
    }
    
    func move(from source: RootRelativePath, to destination: RootRelativePath) async throws {
        let drive = try await ensureDriveInitialized()
        
        do {
            try await drive.copy(from: source, to: destination)
            try await drive.removeFile(at: source)
        } catch {
            throw error
        }
    }
    
    func copy(from source: RootRelativePath, to destination: RootRelativePath) async throws {
        let drive = try await ensureDriveInitialized()
        
        do {
            try await drive.copy(from: source, to: destination)
        } catch {
            throw error
        }
    }
    
    func importFile(from source: URL, to destination: RootRelativePath) async throws {
        let drive = try await ensureDriveInitialized()
        
        do {
            try await drive.upload(from: source, to: destination)
        } catch {
            throw error
        }
    }
    
    func relativeCloudPath(_ from: URL) async throws -> RootRelativePath {
        let pathComponents = from.pathComponents

        guard let rootIndex = pathComponents.firstIndex(of: Constants.rootAppFolder) else {
            return .rootError
        }

        let relativePathComponents = pathComponents[rootIndex...]
        let relativePath = relativePathComponents.joined(separator: "/")

        return RootRelativePath(path: relativePath)
    }
    
    func absoluteCloudPath(_ from: URL) async throws -> URL {
        let drive = try await ensureDriveInitialized()
        
        let relativePath = try await relativeCloudPath(from)

        return try relativePath.fileURL(forRoot: drive.rootDirectory)
    }
    
    func modifyAttributes(of file: RootRelativePath, with updates: (inout URLResourceValues) -> Void) async throws {
        let drive = try await ensureDriveInitialized()

        do {
            var fileURL = try file.fileURL(forRoot: drive.rootDirectory)

            var resourceValues = try fileURL.resourceValues(forKeys: [])

            updates(&resourceValues)

            try fileURL.setResourceValues(resourceValues)
            
            print("Atributos modificados con éxito para el archivo: \(fileURL.lastPathComponent)")
        } catch {
            print("Error al modificar atributos: \(error)")
            throw error
        }
    }
}

extension CloudManager: CloudDriveObserver {
    
    func cloudDriveDidChange(_ drive: CloudDrive, rootRelativePaths: [SwiftCloudDrive.RootRelativePath]) {
    }
}

extension CloudDrive {
    
    enum Error: Swift.Error {
        case queriedWhileNotConnected
        case failedToEnumerateDirectory
    }
    
    public func enumerationOfDirectory(at path: RootRelativePath,
                                       includingPropertiesForKeys keys: [URLResourceKey]? = nil,
                                       options mask: FileManager.DirectoryEnumerationOptions = []) async throws -> [URL]
    {
        guard isConnected else { throw Error.queriedWhileNotConnected }
        let dirURL = try path.directoryURL(forRoot: rootDirectory)
        
        var contentsURLs: [URL] = []
        
        if let enumerator = FileManager().enumerator(at: dirURL, includingPropertiesForKeys: keys, options: mask) {
            for case let url as URL in enumerator {
                contentsURLs.append(url)
            }
        } else {
            throw Error.failedToEnumerateDirectory
        }
        
        return contentsURLs
    }
}
