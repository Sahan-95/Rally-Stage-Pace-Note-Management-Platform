// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol DocumentRepositoryProtocol {
    func saveDocument(_ document: DocumentData) async throws -> DocumentData
    func saveNote(_ noteData: NoteData, _ document: DocumentData) async throws -> DocumentData?
    func loadDocument(_ url: URL) async throws -> DocumentData?
    func existsDocument(id documentId: UUID, name documentName: String, in url: URL) async -> Bool
}
