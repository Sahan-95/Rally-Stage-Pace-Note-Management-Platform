// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

struct ActiveArchive: Codable, Equatable {
    var id: UUID
    private(set) var title: String
    private(set) var shortTitle: String
    var folderUrl: URL
    var date: String
    var type: FileType
    var numPage: Int
    
    var nameWithoutExtension: String {
        folderUrl.deletingPathExtension().lastPathComponent
    }

    var nameExtension: String {
        folderUrl.pathExtension
    }
    
    init(id: UUID, folderUrl: URL, date: String, stageNum: String?, type: FileType, numPage: Int = 0) {
        self.id = id
        self.folderUrl = folderUrl
        self.date = date
        self.type = type
        self.title = ActiveArchive.createTitle(date, folderUrl)
        self.shortTitle = ActiveArchive.createTitle(date, folderUrl)
        self.numPage = numPage
        
        if (stageNum != nil) {
            self.shortTitle = stageNum! + " | " + ActiveArchive.createTitle(date, folderUrl)
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.shortTitle = try container.decode(String.self, forKey: .shortTitle)
        self.folderUrl = try container.decode(URL.self, forKey: .folderUrl)
        self.date = try container.decode(String.self, forKey: .date)
        self.type = try container.decode(FileType.self, forKey: .type)
        self.numPage = try container.decode(Int.self, forKey: .numPage)
    }

    static func createTitle(_ date: String, _ folderUrl: URL) -> String {
        let urlComponents = folderUrl.pathComponents
        guard let indexOfDocuments = urlComponents.firstIndex(of: Constants.rootAppFolder) else {
            return folderUrl.lastPathComponent
        }

        let index = (urlComponents.count > (indexOfDocuments + 4)) ? (indexOfDocuments + 4) : (urlComponents.count > (indexOfDocuments + 2)) ? (indexOfDocuments + 2) : nil
        
        if let validIndex = index, folderUrl.lastPathComponent != urlComponents[validIndex] {
            return folderUrl.lastPathComponent + " | " + urlComponents[validIndex]
        } else {
            return folderUrl.lastPathComponent
        }
    }
    
    static func createShortTitle(_ date: String, _ folderUrl: URL) -> String {
        let urlComponents = folderUrl.pathComponents
        if let indexOfDocuments = urlComponents.firstIndex(of: Constants.rootAppFolder),
           urlComponents.count > (indexOfDocuments + 4) {
            return urlComponents.reversed()[0...(urlComponents.count-indexOfDocuments-4)].joined(separator: " | ")
        } else if let indexOfDocuments = urlComponents.firstIndex(of: Constants.rootAppFolder),
                     urlComponents.count > (indexOfDocuments + 2) {
            return urlComponents[(indexOfDocuments + 2)...].joined(separator: " | ")
        } else {
            return folderUrl.lastPathComponent
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(shortTitle, forKey: .shortTitle)
        try container.encode(folderUrl, forKey: .folderUrl)
        try container.encode(date, forKey: .date)
        try container.encode(type, forKey: .type)
        try container.encode(numPage, forKey: .numPage)
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case shortTitle
        case folderUrl
        case date
        case type
        case numPage
    }
}
