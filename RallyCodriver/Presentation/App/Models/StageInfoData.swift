// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

struct StageInfoData: Codable, Equatable {
    var description: String?
    var ratings: [Rating]
    var tyresElections: [TyresElection]
    var tyresPressuresAndTemperatures: [TyresPressureAndTemperature]?
    var audioFiles: [AudioFile] = []

    static func == (lhs: StageInfoData, rhs: StageInfoData) -> Bool {
        lhs.description?.caseInsensitiveCompare(rhs.description ?? "") == .orderedSame &&
        lhs.ratings == rhs.ratings &&
        lhs.tyresElections == rhs.tyresElections &&
        lhs.tyresPressuresAndTemperatures == rhs.tyresPressuresAndTemperatures &&
        lhs.audioFiles == rhs.audioFiles
    }
}

struct Rating: Codable, Equatable {
    var id = UUID()
    var isDefault: Bool = false
    var key: String
    var value: String

    static func == (lhs: Rating, rhs: Rating) -> Bool {
        lhs.isDefault == rhs.isDefault &&
        lhs.key.caseInsensitiveCompare(rhs.key) == .orderedSame &&
        lhs.value.caseInsensitiveCompare(rhs.value) == .orderedSame
    }
}

struct TyresElection: Codable, Equatable {
    var election: Int
    var avLeft: String = ""
    var avRight: String = ""
    var arLeft: String = ""
    var arRight: String = ""
    var spareLeft: String = ""
    var spareRight: String = ""

    static func == (lhs: TyresElection, rhs: TyresElection) -> Bool {
        lhs.election == rhs.election &&
        lhs.avLeft.caseInsensitiveCompare(rhs.avLeft) == .orderedSame &&
        lhs.avRight.caseInsensitiveCompare(rhs.avRight) == .orderedSame &&
        lhs.arLeft.caseInsensitiveCompare(rhs.arLeft) == .orderedSame &&
        lhs.arRight.caseInsensitiveCompare(rhs.arRight) == .orderedSame &&
        lhs.spareLeft.caseInsensitiveCompare(rhs.spareLeft) == .orderedSame &&
        lhs.spareRight.caseInsensitiveCompare(rhs.spareRight) == .orderedSame
    }
}

struct TyresPressureAndTemperature: Codable, Equatable {
    var election: Int
    var avLeft: String = ""
    var avRight: String = ""
    var arLeft: String = ""
    var arRight: String = ""

    static func == (lhs: TyresPressureAndTemperature, rhs: TyresPressureAndTemperature) -> Bool {
        lhs.election == rhs.election &&
        lhs.avLeft.caseInsensitiveCompare(rhs.avLeft) == .orderedSame &&
        lhs.avRight.caseInsensitiveCompare(rhs.avRight) == .orderedSame &&
        lhs.arLeft.caseInsensitiveCompare(rhs.arLeft) == .orderedSame &&
        lhs.arRight.caseInsensitiveCompare(rhs.arRight) == .orderedSame
    }
}

struct AudioFile: Codable, Equatable {
    var id: UUID = UUID()
    var creationDate: Date
    var name: String
    var audio: Data

    static func == (lhs: AudioFile, rhs: AudioFile) -> Bool {
        lhs.creationDate == rhs.creationDate &&
        lhs.name.caseInsensitiveCompare(rhs.name) == .orderedSame &&
        lhs.audio == rhs.audio
    }
}
