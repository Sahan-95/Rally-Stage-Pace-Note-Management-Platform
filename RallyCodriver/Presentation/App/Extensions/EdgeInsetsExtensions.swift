// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

extension EdgeInsets {
    var verticalSafeArea: CGFloat {
        top + bottom
    }

    var horizontalSafeArea: CGFloat {
        leading + trailing
    }
}
