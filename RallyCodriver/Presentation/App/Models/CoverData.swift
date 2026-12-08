// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

struct CoverData: Codable, Equatable {
    var type: StageType
    var stageRuns: [StageRunData] = []

    static func == (lhs: CoverData, rhs: CoverData) -> Bool {
        lhs.type == rhs.type &&
        lhs.stageRuns == rhs.stageRuns
    }
}

struct StageRunData: Codable, Equatable {
    var id: UUID = UUID()
    var num: String? = nil
    var time: StartTime? = nil
    var name: String
    var needLights: Bool? = nil
    var distance: Double

    static func == (lhs: StageRunData, rhs: StageRunData) -> Bool {
        lhs.id == rhs.id &&
        lhs.num?.compare(rhs.num ?? "") == .orderedSame &&
        lhs.time == rhs.time &&
        lhs.name.compare(rhs.name) == .orderedSame &&
        lhs.needLights == rhs.needLights &&
        lhs.distance == rhs.distance
    }
}
