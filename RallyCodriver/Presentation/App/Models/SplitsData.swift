// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

struct SplitData: Codable, Equatable {
    var version: String? = nil
    var lastUpdate: Date = .now
    var noteSplits: [SplitTimeConfiguration] = []
    var finishSplit: SplitTimeConfiguration? = nil

    static func == (lhs: SplitData, rhs: SplitData) -> Bool {
        lhs.version == rhs.version &&
        lhs.lastUpdate == rhs.lastUpdate &&
        lhs.noteSplits == rhs.noteSplits &&
        lhs.finishSplit == rhs.finishSplit
    }
}
