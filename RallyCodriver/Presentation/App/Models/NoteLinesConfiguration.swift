// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct NoteLinesConfiguration: Codable {
    var lines: Int = 5
    var lineWidth: CGFloat = 2
    var lineColor: Color = .grayMedium
    var selectedLine: Int? = nil
    var selectedColor: Color = .grayLightest
    var pageBackgroundColor: Color = .white
    var isGridActive: Bool = false
    var gridColor: Color = .grayMedium
    var gridWidth: CGFloat = 2
}
