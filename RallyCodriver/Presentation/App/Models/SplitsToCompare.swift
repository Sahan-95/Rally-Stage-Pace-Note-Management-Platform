// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SplitsToCompare: Identifiable {
    var id = UUID()
    var runDate: Date
    var finishTime: Double?
    var splits: [SplitToCompare]
}

struct SplitToCompare: Identifiable {
    let id = UUID()
    let number: Int
    let time: Double?
}
