// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

struct RallyOnActionData: Codable, Equatable {
    var id: UUID = UUID()
    var folderUrl: URL?
    var date: String
    var championship: String
    var rally: String
}
