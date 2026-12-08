// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum DocumentError: Swift.Error {
    case invalidFilename
    case invalidFolderURL
    case documentAlreadyExists
}

enum ArchivesError: Swift.Error {
    case archivePermissions
    case archiveAlreadyExists
}

enum NetworkError: Swift.Error {
    case noInternetConnection
}

class BaseFileRepository: BaseFileRepositoryProtocol {
    
    @Injected var jsonEncoder: JSONEncoderProtocol
    @Injected var jsonDecoder: JSONDecoderProtocol
    
    private let fileManager = FileManager.default
    @MainActor private var cloudManager = CloudManager.shared
    
    open var rootFolderURL: URL {
        let paths = fileManager.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0]
    }
    
    open var rootCodriverFolderURL: URL {
        return rootFolderURL.appendingPathComponent(Constants.rootFolder)
    }
    
    open var rootPersonalDocumentFolderURL: URL {
        return rootFolderURL.appendingPathComponent(Constants.rootPersonalDocumentsFolder)
    }
    
    func create(_ folderName: String?, at url: URL?) async throws -> URL? {
        let folderURL: URL
        
        if let folderName, folderName.isNotEmpty {
            folderURL = (url ?? rootFolderURL).appendingPathComponent(folderName)
        } else {
            folderURL = url ?? rootFolderURL
        }
        
        do {
            let relativePath = try await cloudManager.relativeCloudPath(folderURL)
            try await cloudManager.createFolder(at: relativePath)
            return folderURL
        } catch {
            throw error
        }
        
        //return try await createFolder(at: folderURL)
    }
    
    func createPersonal(_ folderName: String?, at url: URL?) async throws -> URL? {
        let folderURL: URL
        
        if let folderName, folderName.isNotEmpty {
            folderURL = (url ?? rootPersonalDocumentFolderURL).appendingPathComponent(folderName)
        } else {
            folderURL = url ?? rootPersonalDocumentFolderURL
        }
        
        do {
            let relativePath = try await cloudManager.relativeCloudPath(folderURL)
            try await cloudManager.createFolder(at: relativePath)
            return folderURL
        } catch {
            throw error
        }
        
        //return try await createFolder(at: folderURL)
    }
    
    @discardableResult
    func delete(_ url: URL) async throws -> Bool {
        do {
            let relativePath = try await cloudManager.relativeCloudPath(url)
            if (isDirectory(url)) {
                try await cloudManager.deleteFolder(at: relativePath)
            }
            else {
                try await cloudManager.delete(at: relativePath)
            }

            //try fileManager.removeItem(at: url)
            
            return true
        } catch {
            print("Error deleting file: \(error)")
            throw error
        }
    }
    
    func isDirectory(_ url: URL) -> Bool {
        let deletingPathExtension = url.deletingPathExtension()
        return deletingPathExtension.lastPathComponent.compare(url.lastPathComponent) == .orderedSame
    }
    
    func loadFolder(_ url: URL, withSubdirectories: Bool = false) async throws -> [URL]? {
        var options: FileManager.DirectoryEnumerationOptions = [ .skipsHiddenFiles]
        if !withSubdirectories {
            options.insert(.skipsSubdirectoryDescendants)
        }

        do {
            let relativePath = try await cloudManager.relativeCloudPath(url)
            return try await cloudManager.loadFolder(at: relativePath,
                                                     includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                     options: options)
        } catch {
            throw error
        }
                
        /*
        guard let enumerator = fileManager.enumerator(at: url,
                                                      includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                      options: options) else {
            print("Error: Unable to enumerate folder.")
            return nil
        }
        
        return enumerator.compactMap { $0 as? URL }*/
    }
    
    func loadFolderWithHidden(_ url: URL) async throws -> [URL]? {
        do {
            let relativePath = try await cloudManager.relativeCloudPath(url)
            return try await cloudManager.loadFolder(at: relativePath,
                                                     includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                     options: [.skipsSubdirectoryDescendants])
        } catch {
            throw error
        }
    }
    
    func loadLocalFolderWithHidden(_ url: URL) -> [URL]? {
        guard let enumerator = fileManager.enumerator(at: url,
                                                      includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                      options: [.skipsSubdirectoryDescendants]) else {
            print("Error: Unable to enumerate folder.")
            return nil
        }
        
        return enumerator.compactMap { $0 as? URL }
    }
    
    func createFolder(at folderURL: URL) async throws -> URL? {
        do {
            let relativePath = try await cloudManager.relativeCloudPath(folderURL)
            try await cloudManager.createFolder(at: relativePath)
            
            //try fileManager.createDirectory(at: folderURL,
            //                                withIntermediateDirectories: true,
            //                                attributes: nil)
            
            return folderURL
        } catch {
            print("Failed to create folder error: \(error)")
            throw error
        }
    }

    func searchInRootFiles(_ query: String, in folder: String? = nil) async -> [URL]? {
        var folderURL = rootCodriverFolderURL
        if let folder {
            folderURL = folderURL.appendingPathComponent(folder)
        }

        return await search(in: folderURL,
                            query: query)
    }

    func searchInPersonalDocsFiles(_ query: String, in folder: String? = nil) async -> [URL]? {
        var folderURL = rootPersonalDocumentFolderURL
        if let folder {
            folderURL = folderURL.appendingPathComponent(folder)
        }

        return await search(in: folderURL,
                            query: query)
    }

    func getArchiveAttributes(for url: URL) -> (creationDate: Date?, modificationDate: Date?) {
        do {
            let attributes = try fileManager.attributesOfItem(atPath: url.path)
            
            let creationDate = attributes[.creationDate] as? Date
            let modificationDate = attributes[.modificationDate] as? Date

            return (creationDate, modificationDate)
        } catch {
            print("Error retrieving attributes: \(error)")
            return (nil, nil)
        }
    }

    func fileExists(withName fileName: String) -> Bool {
        let filePath = URL(fileURLWithPath: rootCodriverFolderURL.path).appendingPathComponent(fileName).path
        return fileManager.fileExists(atPath: filePath)
    }

    func filePersonalDocumentsExists(withName fileName: String) -> Bool {
        let filePath = URL(fileURLWithPath: rootPersonalDocumentFolderURL.path).appendingPathComponent(fileName).path
        return fileManager.fileExists(atPath: filePath)
    }

    func search(in url: URL, query: String) async -> [URL]? {
        do {
            let relativePath = try await cloudManager.relativeCloudPath(url)
            let contents = try await cloudManager.loadItemsFromFolder(at: relativePath,
                                                                      includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                                      options: [.skipsHiddenFiles])
            
            return contents.compactMap { url in
                if !isDirectory(url) {
                    return url.lastPathComponent.localizedCaseInsensitiveContains(query) ? url : nil
                } else {
                    return nil
                }
            }
        } catch {
            return nil
        }

        /*
        guard let enumerator = await fileManager.enumerator(at: url,
                                                            includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                            options: [.skipsHiddenFiles]) else {
            print("Error: Unable to enumerate folder.")
            return nil
        }

        return enumerator.compactMap { url in
            guard let url = url as? URL else { return nil }
            if !isDirectory(url) {
                return url.lastPathComponent.localizedCaseInsensitiveContains(query) ? url : nil
            } else {
                return nil
            }
        }*/
    }

    func rename(from sourceURL: URL, to name: String) async throws -> String {
        do {
            let oldExtension = sourceURL.pathExtension
            let oldPath = sourceURL.deletingLastPathComponent()
            var newName = name
            
            if oldExtension.isNotEmpty {
                newName = name.appending(".\(oldExtension)")
            }

            let newURL = oldPath.appending(path: newName)
            let newPath = newURL.path

            // Check if the new path is available
            let relativePath = try await cloudManager.relativeCloudPath(newURL)
            guard (isDirectory(newURL)) ? try await !cloudManager.existsFolder(at: relativePath) : try await !cloudManager.exists(at: relativePath) else {
                throw ArchivesError.archiveAlreadyExists
            }
            
            //guard !fileManager.fileExists(atPath: newPath) else {
            //    throw ArchivesError.archiveAlreadyExists
            //}

            let relativeSourcePath = try await cloudManager.relativeCloudPath(sourceURL)
            if (isDirectory(newURL)) {
                try await cloudManager.moveFolder(from: relativeSourcePath, to: relativePath)
            }
            else {
                try await cloudManager.move(from: relativeSourcePath, to: relativePath)
            }
            
            //try fileManager.moveItem(atPath: sourceURL.path,
            //                         toPath: newPath)

            return newPath
        } catch {
            print("Error rename archive: \(error)")
            throw error
        }
    }

    func copy(from sourceURL: URL, to destinationURL: URL, addingDuplicates: Bool = false, overwrite: Bool = false) async throws -> Bool {
        do {
            let _ = sourceURL.startAccessingSecurityScopedResource()
            defer { sourceURL.stopAccessingSecurityScopedResource() }

            var destinationCopyURL = destinationURL.appending(path: sourceURL.lastPathComponent)

            // Check if the new path is available
            let relativePath = try await cloudManager.relativeCloudPath(destinationCopyURL)
            let fileExists = (isDirectory(destinationCopyURL)) ? try await cloudManager.existsFolder(at: relativePath) : try await cloudManager.exists(at: relativePath)
            
            //let fileExists = fileManager.fileExists(atPath: destinationCopyURL.path)

            if addingDuplicates && fileExists {
                let pathExtension = sourceURL.pathExtension
                let copyPath = sourceURL.deletingPathExtension().lastPathComponent.appending(" Copy")
                destinationCopyURL = destinationURL.appending(path: copyPath.appending(".\(pathExtension)"))
            } else if overwrite && fileExists {
                if (isDirectory(destinationCopyURL)) {
                    try await cloudManager.deleteFolder(at: relativePath)
                }
                else {
                    try await cloudManager.delete(at: relativePath)
                }
                    
                //try fileManager.removeItem(at: destinationCopyURL)
            } else if !addingDuplicates, !overwrite, fileExists {
                if fileExists {
                    throw ArchivesError.archiveAlreadyExists
                }
            }

            let relativeSourcePath = try await cloudManager.relativeCloudPath(sourceURL)
            if await (relativeSourcePath == cloudManager.getRootError()) {
                try await cloudManager.importFile(from: sourceURL, to: relativePath)
            }
            else {
                try await cloudManager.copy(from: relativeSourcePath, to: relativePath)
            }

            //try fileManager.copyItem(atPath: sourceURL.path,
            //                         toPath: destinationCopyURL.path)
            
            return true
        } catch {
            print("Error copy archive: \(error)")
            return false
        }
    }

    func move(from sourceURL: URL, to destinationURL: URL, overwrite: Bool = false) async throws -> Bool {
        do {
            let destinationMoveURL = destinationURL.appending(path: sourceURL.lastPathComponent)
            //let destinationPath = destinationMoveURL.path

            // Check if the new path is available
            let relativePath = try await cloudManager.relativeCloudPath(destinationMoveURL)
            let fileExists = (isDirectory(destinationMoveURL)) ? try await cloudManager.existsFolder(at: relativePath) : try await cloudManager.exists(at: relativePath)
            
            //let fileExists = fileManager.fileExists(atPath: destinationPath)
            
            if overwrite && fileExists {
                if (isDirectory(destinationMoveURL)) {
                    try await cloudManager.deleteFolder(at: relativePath)
                }
                else {
                    try await cloudManager.delete(at: relativePath)
                }
                
                //try fileManager.removeItem(at: destinationMoveURL)
            } else if !overwrite, fileExists {
                if fileExists {
                    throw ArchivesError.archiveAlreadyExists
                }
            }

            let relativeSourcePath = try await cloudManager.relativeCloudPath(sourceURL)
            if (isDirectory(destinationMoveURL)) {
                try await cloudManager.moveFolder(from: relativeSourcePath, to: relativePath)
            }
            else {
                try await cloudManager.move(from: relativeSourcePath, to: relativePath)
            }

            //try fileManager.moveItem(atPath: sourceURL.path,
            //                         toPath: destinationPath)

            return true
        } catch {
            print("Error move archive: \(error)")
            return false
        }
    }
    
    func copy(local sourceURL: URL, to destinationURL: URL) async throws -> Bool {
        do {
            let _ = sourceURL.startAccessingSecurityScopedResource()
            defer { sourceURL.stopAccessingSecurityScopedResource() }

            // Check if the new path is available
            let relativePath = try await cloudManager.relativeCloudPath(destinationURL)
            let fileExists = (isDirectory(destinationURL)) ? try await cloudManager.existsFolder(at: relativePath) : try await cloudManager.exists(at: relativePath)
            
            if fileExists {
                throw ArchivesError.archiveAlreadyExists
            }
            
            let destinationCloud = try await cloudManager.absoluteCloudPath(destinationURL)

            try fileManager.copyItem(atPath: sourceURL.path,
                                     toPath: destinationCloud.path)
            
            return true
        } catch {
            print("Error copy archive: \(error)")
            return false
        }
    }
}
