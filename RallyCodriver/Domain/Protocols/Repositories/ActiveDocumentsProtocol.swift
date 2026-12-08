// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol ActiveDocumentsProtocol: BaseFileRepository {
    func addArchive(_ archive: any ArchiveProtocol) async throws
    func removeArchive(_ archive: any ArchiveProtocol) async throws
    func navigateToArchive(_ url: URL) async throws
}
