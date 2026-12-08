// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import UIKit

struct NoteData: Codable, Equatable {
    var creationDate: Date?
    var modificationDate: Date?
    var version: String?
    var canvases: [CanvasData]
    var splits: SplitData
    var lastShownPage: UUID?
    var canvasSize: CGSize
    var canvasLandscapeSize: CGSize?
    var canvasLandscapeLinesNumber: Int?
    var canvasOrientation: SimpleOrientation
    var deviceSize: CGSize?
    var hasImages: Bool?

    var portraitFromLandscapeScaleFactor: CGFloat {
        guard let canvasLandscapeSize else { return 1 }
        return canvasSize.height / canvasLandscapeSize.height
    }

    var landscapeFromPortraiScaleFactor: CGFloat {
        guard let canvasLandscapeSize else { return 1 }
        return canvasLandscapeSize.height / canvasSize.height
    }

    enum CodingKeys: String, CodingKey {
        case creationDate
        case modificationDate
        case version
        case canvases
        case splits
        case lastShownPage
        case canvasSize
        case canvasLandscapeSize
        case canvasLandscapeLinesNumber
        case canvasOrientation
        case deviceSize
        case hasImages
    }

    init(
        creationDate: Date? = nil,
        modificationDate: Date? = nil,
        version: String? = nil,
        canvases: [CanvasData] = [],
        splits: SplitData,
        lastShownPage: UUID? = nil,
        canvasSize: CGSize = .zero,
        canvasLandscapeSize: CGSize? = nil,
        canvasLandscapeLinesNumber: Int? = nil,
        canvasOrientation: SimpleOrientation = .portrait,
        deviceSize: CGSize? = nil,
        hasImages: Bool? = false
    ) {
        self.creationDate = creationDate
        self.modificationDate = modificationDate
        self.version = version
        self.canvases = canvases
        self.splits = splits
        self.lastShownPage = lastShownPage
        self.canvasSize = canvasSize
        self.canvasLandscapeSize = canvasLandscapeSize
        self.canvasLandscapeLinesNumber = canvasLandscapeLinesNumber
        self.canvasOrientation = canvasOrientation
        self.deviceSize = deviceSize
        self.hasImages = hasImages
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        creationDate = try container.decodeIfPresent(Date.self, forKey: .creationDate)
        modificationDate = try container.decodeIfPresent(Date.self, forKey: .modificationDate)
        version = try container.decode(String.self, forKey: .version)
        canvases = try container.decode([CanvasData].self, forKey: .canvases)
        splits = try container.decode(SplitData.self, forKey: .splits)
        lastShownPage = try container.decodeIfPresent(UUID.self, forKey: .lastShownPage)
        canvasSize = try container.decode(CGSize.self, forKey: .canvasSize)
        canvasLandscapeSize = try container.decodeIfPresent(CGSize.self, forKey: .canvasLandscapeSize)
        canvasLandscapeLinesNumber = try container.decodeIfPresent(Int.self, forKey: .canvasLandscapeLinesNumber)
        canvasOrientation = try container.decodeIfPresent(SimpleOrientation.self, forKey: .canvasOrientation) ?? .portrait
        deviceSize = try container.decodeIfPresent(CGSize.self, forKey: .deviceSize)
        hasImages = try container.decodeIfPresent(Bool.self, forKey: .hasImages) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encodeIfPresent(creationDate, forKey: .creationDate)
        try container.encodeIfPresent(modificationDate, forKey: .modificationDate)
        try container.encode(version, forKey: .version)
        try container.encode(canvases, forKey: .canvases)
        try container.encode(splits, forKey: .splits)
        try container.encodeIfPresent(lastShownPage, forKey: .lastShownPage)
        try container.encode(canvasSize, forKey: .canvasSize)
        try container.encodeIfPresent(canvasLandscapeSize, forKey: .canvasLandscapeSize)
        try container.encodeIfPresent(canvasLandscapeLinesNumber, forKey: .canvasLandscapeLinesNumber)
        try container.encode(canvasOrientation, forKey: .canvasOrientation)
        try container.encodeIfPresent(deviceSize, forKey: .deviceSize)
        try container.encodeIfPresent(hasImages, forKey: .hasImages)
    }

    static func == (lhs: NoteData, rhs: NoteData) -> Bool {
        lhs.creationDate == rhs.creationDate &&
        lhs.modificationDate == rhs.modificationDate &&
        lhs.version == rhs.version &&
        lhs.canvases == rhs.canvases &&
        lhs.splits == rhs.splits &&
        lhs.lastShownPage == rhs.lastShownPage &&
        lhs.canvasSize == rhs.canvasSize &&
        lhs.canvasLandscapeSize == rhs.canvasLandscapeSize &&
        lhs.canvasLandscapeLinesNumber == rhs.canvasLandscapeLinesNumber &&
        lhs.canvasOrientation == rhs.canvasOrientation &&
        lhs.deviceSize == rhs.deviceSize &&
        lhs.hasImages == rhs.hasImages
    }
}

struct CanvasData: Codable, Equatable {
    var id: UUID
    var data: Data
    var image: Data?
    var iconStamps: [IconStampData]?

    static func == (lhs: CanvasData, rhs: CanvasData) -> Bool {
        lhs.id == rhs.id && lhs.data == rhs.data && lhs.image == rhs.image && lhs.iconStamps == rhs.iconStamps
    }
}
