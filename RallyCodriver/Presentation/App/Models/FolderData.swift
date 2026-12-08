// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum FolderType: String, Codable {
    case year
    case championship
    case rally
    case folder
    case settings
}

struct FolderData: ArchiveProtocol {
    var id: UUID = UUID()
    var creationDate: Date?
    var modificationDate: Date?
    var name: String
    var stageNum: String?
    var url: URL
    var type: ArchiveType
    var folders: [FolderData] = []
    var files: [FileData] = []

    var nameWithoutExtension: String {
        url.deletingPathExtension().lastPathComponent
    }
}
