// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum ArchiveType: Comparable, Codable {
    case folder
    case file
}

protocol ArchiveProtocol: Hashable {
    var id: UUID { get }
    var creationDate: Date? { get set }
    var modificationDate: Date? { get set }
    var name: String { get set }
    var stageNum: String? { get set }
    var nameWithoutExtension: String { get }
    var url: URL { get set }
    var type: ArchiveType { get set }
}
