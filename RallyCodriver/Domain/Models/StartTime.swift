// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

struct StartTime: Codable, Equatable {
    var hours: Int
    var minutes: Int
    var seconds: Int

    var toFormattedTime: String {
        String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    var toFormattedShortTime: String {
        String(format: "%02d:%02d", hours, minutes)
    }

    static func == (lhs: StartTime, rhs: StartTime) -> Bool {
        lhs.hours == rhs.hours &&
        lhs.minutes == rhs.minutes &&
        lhs.seconds == rhs.seconds
    }
}
