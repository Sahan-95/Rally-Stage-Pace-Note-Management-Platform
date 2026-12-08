// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol ArchivesRepositoryProtocol: BaseFileRepository {
    func createRootFolders() async throws
    func createRallyDefaultFolders(_ url: URL) async throws
    func loadRootFolder() async throws -> [URL]?
    func loadRootPersonalFolder() async throws -> [URL]?
}
