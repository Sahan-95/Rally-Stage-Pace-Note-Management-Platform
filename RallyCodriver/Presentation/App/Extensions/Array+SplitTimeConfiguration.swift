// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

/*
extension Array where Element == SplitTimeConfiguration {
    var sortedSplits: [SplitTimeConfiguration] {
        sorted {
            $0.number < $1.number ||
            ($0.number == $1.number &&
             ($0.lineNumber < $1.lineNumber ||
              $0.lineNumber == $1.lineNumber && $0.positionX < $1.positionX))
        }
    }
}
*/

extension Array where Element == SplitTimeConfiguration {
    var sortedSplits: [SplitTimeConfiguration] {
        sorted { lhs, rhs in
            if lhs.pageNumber != rhs.pageNumber {
                return lhs.pageNumber ?? 0 < rhs.pageNumber ?? 0
            }
            if lhs.number != rhs.number {
                return lhs.number < rhs.number
            }
            if lhs.lineNumber != rhs.lineNumber {
                return lhs.lineNumber < rhs.lineNumber
            }
            return lhs.positionX < rhs.positionX
        }
    }
}
