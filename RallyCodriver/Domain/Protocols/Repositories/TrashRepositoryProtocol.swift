// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol TrashRepositoryProtocol {
    @discardableResult
    func createTrashFolder() async throws -> Bool
    func getUrlTrashFolder() -> URL?
    func saveArchive(_ url: URL) async throws -> Bool
    func moveToTrash(from sourceURL: URL, to destinationURL: URL) async throws -> Bool
    func moveFromTrash(from sourceURL: URL, to destinationURL: URL) async throws -> Bool
}
