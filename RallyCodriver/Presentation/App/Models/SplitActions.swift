// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI

struct SplitActions {
    let removeSplit: (_ id: UUID) -> Void
    let addSplit: (_ pageId: UUID, _ touchPoint: CGPoint) -> Void
    let moveSplit: (_ split: SplitTimeConfiguration, _ pageId: UUID, _ touchPoint: CGPoint) -> Void
    var isAddSplitTapped: () -> Bool
}
