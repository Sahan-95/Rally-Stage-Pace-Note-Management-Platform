// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import CoreGraphics

/// Represents a persisted icon stamp placed on a canvas page.
struct IconStampData: Codable, Equatable {
    let assetName: String
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat

    var origin: CGPoint {
        CGPoint(x: x, y: y)
    }

    var size: CGSize {
        CGSize(width: width, height: height)
    }

    var frame: CGRect {
        CGRect(origin: origin, size: size)
    }

    static func shouldRenderWithOriginalColor(assetName: String) -> Bool {
        originalColorAssets.contains(assetName)
    }

    private static let originalColorAssets: Set<String> = [
        "ic_electric_plug"
    ]
}
