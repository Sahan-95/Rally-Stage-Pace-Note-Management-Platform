// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

extension Alignment: CustomStringConvertible {
    public var description: String {
        switch self {
            case .bottomTrailing: return .alignmentBottomTrailling
            case .bottomLeading: return .alignmentBottomLeading
            case .topTrailing: return .alignmentTopTrailling
            case .topLeading: return .alignmentTopLeading
            default: return .none
        }
    }
}
