// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum StageType: Codable {
    case specialStage
    case shakedown
    case test
    case notebook

    var toString: String {
        switch self {
            case .specialStage: return .stageSpecialStage
            case .shakedown: return .stageShakedownQualifying
            case .test: return .stageTest
            case .notebook: return .stageNotebook
        }
    }
}

struct StageData: Codable, Equatable {
    var version: String? = nil
    var year: String
    var championship: String
    var rally: String
    var name: String?
    var distance: Double?
    var driver: String?
    var car: String?
    var coverData: CoverData?
    var stageInfo: StageInfoData?

    static func == (lhs: StageData, rhs: StageData) -> Bool {
        lhs.version == rhs.version &&
        lhs.year == rhs.year &&
        lhs.championship.caseInsensitiveCompare(rhs.championship) == .orderedSame &&
        lhs.rally.caseInsensitiveCompare(rhs.rally) == .orderedSame &&
        lhs.name?.caseInsensitiveCompare(rhs.name ?? "") == .orderedSame &&
        lhs.distance == rhs.distance &&
        lhs.driver?.caseInsensitiveCompare(rhs.driver ?? "") == .orderedSame &&
        lhs.car?.caseInsensitiveCompare(rhs.car ?? "") == .orderedSame &&
        lhs.coverData == rhs.coverData &&
        lhs.stageInfo == rhs.stageInfo
    }
}
