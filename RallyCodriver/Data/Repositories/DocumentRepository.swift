// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

class DocumentRepository: BaseFileRepository, DocumentRepositoryProtocol {

    private let fileManager = FileManager.default
    private let fileExtension = ".\(FileType.rc.rawValue)"
    @MainActor private var cloudManager = CloudManager.shared

    func saveDocument(_ document: DocumentData) async throws -> DocumentData {
        guard let filename = filename(from: document) else {
            throw DocumentError.invalidFilename
        }

        var documentToSave = document
        var urlFolder: URL?
        if documentToSave.fileUrl == nil {
            let urlYear = rootCodriverFolderURL.appendingPathComponent("\(document.stageData.year)")
            let urlChampionship = urlYear.appendingPathComponent("\(document.stageData.championship)")
            let urlRally = urlChampionship.appendingPathComponent("\(document.stageData.rally)")

            // Save file URL
            urlFolder = urlRally
        } else {
            if let fileURL = documentToSave.fileUrl {
                if !isDirectory(fileURL) {
                    urlFolder = fileURL.deletingLastPathComponent()
                } else {
                    urlFolder = fileURL
                }
            }
        }

        guard let urlFolder = urlFolder else {
            print("Failed to save document file URL error")
            throw DocumentError.invalidFolderURL
        }

        let documentName = documentToSave.filename
        if let documentName,
           await existsDocument(id: documentToSave.id,
                                name: documentName,
                                in: urlFolder) {
            throw DocumentError.documentAlreadyExists
        }

        do {
            let urlDocument = urlFolder.appendingPathComponent("\(filename)")

            if let oldDocumentURL = documentToSave.fileUrl, oldDocumentURL != urlDocument, !isDirectory(oldDocumentURL) {
                let _ = try? await delete(oldDocumentURL)
            }

            let relativeFolderPath = try await cloudManager.relativeCloudPath(urlFolder)
            try await cloudManager.createFolder(at: relativeFolderPath)
            //try fileManager.createDirectory(at: urlFolder,
            //                                withIntermediateDirectories: true,
            //                                attributes: nil)

            if document.creationDate == nil {
                documentToSave.creationDate = .now
            }
            documentToSave.modificationDate = .now
            documentToSave.version = Versions.document
            documentToSave.stageData.name = documentName
            documentToSave.stageData.version = Versions.stageData
            documentToSave.fileUrl = urlDocument
            
            let data = try jsonEncoder.encode(documentToSave)
            //try data.write(to: urlDocument, options: .atomic)
            
            let relativeFilePath = try await cloudManager.relativeCloudPath(urlDocument)
            try await cloudManager.save(data, at: relativeFilePath)

            return documentToSave
        } catch {
            print("Failed to save document file: \(error)")
            throw error
        }
    }
    
    func saveNote(_ noteData: NoteData, _ document: DocumentData) async throws -> DocumentData? {
        do {
            guard let fileUrl = document.fileUrl else { return nil }

            var noteDataToSave = noteData
            noteDataToSave.version = Versions.notes
            noteDataToSave.creationDate = noteData.creationDate ?? .now
            noteDataToSave.modificationDate = .now

            var documentToSave = document
            documentToSave.version = Versions.document
            documentToSave.noteData = noteDataToSave
            documentToSave.modificationDate = .now

            let data = try jsonEncoder.encode(documentToSave)
            //try data.write(to: fileUrl, options: .atomic)
            
            let relativePath = try await cloudManager.relativeCloudPath(fileUrl)
            try await cloudManager.save(data, at: relativePath)
            
            return documentToSave
        } catch {
            print("Error updating note data on document \(error)")
            return nil
        }
    }

    func loadDocument(_ url: URL) async throws -> DocumentData? {
        guard "." + url.pathExtension == fileExtension else { return nil }

        do {
            let relativePath = try await cloudManager.relativeCloudPath(url)
            let data = try await cloudManager.load(at: relativePath)
            
            //let data = try Data(contentsOf: url)
            var document = try jsonDecoder.decode(DocumentData.self, from: data)
            document.fileUrl = try await cloudManager.absoluteCloudPath(url)

            let documentDates = getArchiveAttributes(for: document.fileUrl!)
            if document.creationDate == nil, let creationDate = documentDates.creationDate {
                document.creationDate = creationDate
            }
            if document.modificationDate == nil, let modificationDate = documentDates.modificationDate {
                document.modificationDate = modificationDate
            }

            return document
        } catch {
            print("Failed to load Document file: \(error)")
            throw error
        }
    }

    func existsDocument(id documentId: UUID, name documentName: String, in url: URL) async -> Bool {
        guard let filesUrls = await search(in: url, query: fileExtension) else { return false }

        var index: Int = 0
        var documentExists = false
        while !documentExists && (index < filesUrls.count) {
            if let fileUrl = filesUrls[safe: index],
               let document = try? await loadDocument(fileUrl) {
                documentExists = (document.filename?.caseInsensitiveCompare(documentName) == .orderedSame && document.id != documentId)
            }
            index += 1
        }

        return documentExists
    }

    private func loadAllDocuments(for url: URL) async -> [DocumentData] {
        return []
    }

    private func filename(from document: DocumentData) -> String? {
        if let filename = document.filename {
            return filename.trimmingCharacters(in: .whitespacesAndNewlines).appending(fileExtension)
        } else {
            return nil
        }
    }
}
