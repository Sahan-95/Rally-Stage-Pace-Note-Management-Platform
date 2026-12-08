// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol SaveNoteDataUseCaseProtocol {
    @discardableResult
    func save(for noteData: NoteData, to document: DocumentData) async -> DocumentData?
}

final class SaveNoteDataUseCase: SaveNoteDataUseCaseProtocol {
    @Injected private var documentRepository: DocumentRepositoryProtocol

    @discardableResult
    func save(for noteData: NoteData, to document: DocumentData) async -> DocumentData? {
        do {
            return try await documentRepository.saveNote(noteData, document)
        } catch {
            return nil
        }
    }
}
