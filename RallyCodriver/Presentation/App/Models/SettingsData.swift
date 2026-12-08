// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI

// MARK: - Settings Type -
enum SettingsType: Comparable {
    case fromGlobal
    case fromNotes
}

enum GlobalSettingsSelected: Codable {
    case codriverApp
    case profile
    case settingsTemplates
    case trash
}

// MARK: - SettingsData -
struct SettingsData: Identifiable, Codable {
    var id: UUID
    var creationDate: Date?
    var modificationDate: Date?
    var version: String?
    var name: String
    var pageLines: Int
    var modeN: NoteSettings
    var modeR: NoteSettings
    var modeP: NoteSettings
    var filename: String?
    var fileUrl: URL?
    var distanceUnitType: DistanceUnitType
    var isFavorite: Bool

    private enum CodingKeys: String, CodingKey {
        case id
        case creationDate
        case modificationDate
        case version
        case name
        case pageLines
        case modeN
        case modeR
        case modeP
        case filename
        case fileUrl
        case distanceUnitType
        case isFavorite
    }

    init(
        id: UUID,
        creationDate: Date? = nil,
        modificationDate: Date? = nil,
        version: String? = nil,
        name: String,
        pageLines: Int,
        modeN: NoteSettings,
        modeR: NoteSettings,
        modeP: NoteSettings,
        filename: String? = nil,
        fileUrl: URL? = nil,
        distanceUnitType: DistanceUnitType,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.creationDate = creationDate
        self.modificationDate = modificationDate
        self.version = version
        self.name = name
        self.pageLines = pageLines
        self.modeN = modeN
        self.modeR = modeR
        self.modeP = modeP
        self.filename = filename
        self.fileUrl = fileUrl
        self.distanceUnitType = distanceUnitType
        self.isFavorite = isFavorite
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(UUID.self, forKey: .id)
        creationDate = try container.decodeIfPresent(Date.self, forKey: .creationDate)
        modificationDate = try container.decodeIfPresent(Date.self, forKey: .modificationDate)
        version = try container.decode(String.self, forKey: .version)
        name = try container.decode(String.self, forKey: .name)
        pageLines = try container.decode(Int.self, forKey: .pageLines)
        modeN = try container.decode(NoteSettings.self, forKey: .modeN)
        modeR = try container.decode(NoteSettings.self, forKey: .modeR)
        modeP = try container.decodeIfPresent(NoteSettings.self, forKey: .modeP) ?? NoteSettings(orientation: .portrait,
                                                                                                 scrollType: .fullPage,
                                                                                                 pageNumberAlignment: .bottomTrailing,
                                                                                                 pageCounterType: .foward,
                                                                                                 toolEraserType: .vector,
                                                                                                 pageSettings: .init(),
                                                                                                 toolsSettings: [],
                                                                                                 magicButtonsSettings: [])
        modeP.toolsSettings = modeN.toolsSettings
        
        filename = try container.decodeIfPresent(String.self, forKey: .filename)
        fileUrl = try container.decodeIfPresent(URL.self, forKey: .fileUrl)
        distanceUnitType = try container.decodeIfPresent(DistanceUnitType.self, forKey: .distanceUnitType) ?? .km
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(creationDate, forKey: .creationDate)
        try container.encodeIfPresent(modificationDate, forKey: .modificationDate)
        try container.encode(version, forKey: .version)
        try container.encode(name, forKey: .name)
        try container.encode(pageLines, forKey: .pageLines)
        try container.encode(modeN, forKey: .modeN)
        try container.encode(modeR, forKey: .modeR)
        try container.encode(modeP, forKey: .modeP)
        try container.encodeIfPresent(filename, forKey: .filename)
        try container.encodeIfPresent(fileUrl, forKey: .fileUrl)
        try container.encode(distanceUnitType, forKey: .distanceUnitType)
        try container.encode(isFavorite, forKey: .isFavorite)
    }
}
