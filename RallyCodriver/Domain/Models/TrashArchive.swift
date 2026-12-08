// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct TrashArchive: Codable, Equatable {
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    var originalUrl: URL
    var trashUrl: URL
    var dateDeleted: String
    var type: ArchiveType
    var fileType: FileType?

    var originalName: String {
        originalUrl.lastPathComponent
    }

    var originalStackURL: String {
        getArchiveNavigationStackUseCase.navigationStack(for: originalUrl)
    }

    var trashName: String {
        trashUrl.lastPathComponent
    }

    var trashStackURL: String {
        getArchiveNavigationStackUseCase.navigationStack(for: trashUrl)
    }

    var nameExtension: String {
        originalUrl.pathExtension
    }

    var icon: Image {
        switch type {
            case .file:
                fileType?.icon ?? .iconDocumentsFileUnknown
            case .folder:
                Image.iconDocumentsFolder
        }
    }


    init(originalUrl: URL, trashUrl: URL, dateDeleted: String, type: ArchiveType, fileType: FileType? = nil) {
        self.originalUrl = originalUrl
        self.trashUrl = trashUrl
        self.dateDeleted = dateDeleted
        self.type = type
        self.fileType = fileType
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.originalUrl = try container.decode(URL.self, forKey: .originalUrl)
        self.trashUrl = try container.decode(URL.self, forKey: .trashUrl)
        self.dateDeleted = try container.decode(String.self, forKey: .dateDeleted)
        self.type = try container.decode(ArchiveType.self, forKey: .type)
        self.fileType = try container.decodeIfPresent(FileType.self, forKey: .fileType)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(originalUrl, forKey: .originalUrl)
        try container.encode(trashUrl, forKey: .trashUrl)
        try container.encode(dateDeleted, forKey: .dateDeleted)
        try container.encode(type, forKey: .type)
        try container.encodeIfPresent(fileType, forKey: .fileType)
    }

    enum CodingKeys: String, CodingKey {
        case originalUrl
        case trashUrl
        case dateDeleted
        case type
        case fileType
    }

    static func == (lhs: TrashArchive, rhs: TrashArchive) -> Bool {
        lhs.originalUrl == rhs.originalUrl &&
        lhs.trashUrl == rhs.trashUrl &&
        lhs.dateDeleted == rhs.dateDeleted &&
        lhs.type == rhs.type &&
        lhs.fileType == rhs.fileType
    }
}
