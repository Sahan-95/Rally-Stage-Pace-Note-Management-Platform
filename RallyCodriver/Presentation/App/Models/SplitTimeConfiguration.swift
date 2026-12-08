// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

struct SplitTimeConfiguration: Identifiable, Codable, Equatable { // aquí
    var id = UUID()
    var pageId: UUID
    var number: Int
    var lineNumber: Int
    var pageNumber: Int?
    var positionX: CGFloat
    var positionY: CGFloat? = nil
    var times: [SplitTime] = []
    var lastUpdate: Date = .now
    
    func copy(
        id: UUID? = nil,
        pageId: UUID? = nil,
        number: Int? = nil,
        lineNumber: Int? = nil,
        pageNumber: Int? = nil,
        positionX: CGFloat? = nil,
        positionY: CGFloat? = nil,
        times: [SplitTime]? = nil,
        lastUpdate: Date? = nil
    ) -> SplitTimeConfiguration {
        .init(
            id: id ?? self.id,
            pageId: pageId ?? self.pageId,
            number: number ?? self.number,
            lineNumber: lineNumber ?? self.lineNumber,
            pageNumber: pageNumber ?? self.pageNumber,
            positionX: positionX ?? self.positionX,
            positionY: positionY ?? self.positionY,
            times: times ?? self.times,
            lastUpdate: lastUpdate ?? self.lastUpdate
        )
    }

    static func == (lhs: SplitTimeConfiguration, rhs: SplitTimeConfiguration) -> Bool {
        lhs.id == rhs.id &&
        lhs.pageId == rhs.pageId &&
        lhs.number == rhs.number &&
        lhs.lineNumber == rhs.lineNumber &&
        lhs.positionX == rhs.positionX &&
        lhs.positionY == rhs.positionY &&
        lhs.times == rhs.times &&
        lhs.lastUpdate == rhs.lastUpdate
    }
}

struct SplitTime: Identifiable, Codable, Equatable {
    var id = UUID()
    var timedDate: Date = .now
    var time: Double? = nil

    static func == (lhs: SplitTime, rhs: SplitTime) -> Bool {
        lhs.id == rhs.id &&
        lhs.timedDate == rhs.timedDate &&
        lhs.time == rhs.time
    }
}
