// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI

extension Collection {
    var isNotEmpty: Bool {
        return !self.isEmpty
    }
    
    subscript(safe index: Index) -> Iterator.Element? {
        return (startIndex..<endIndex).contains(index) ? self[index] : nil
    }
}
