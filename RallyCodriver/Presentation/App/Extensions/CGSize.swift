// Copyright ©2023 Rally Solutions. All rights reserved.

import UIKit

enum iPadSizes: CGFloat {
    case small = 810
    case big = 835
}

extension CGSize {
    private var defaultScreenWidth: CGFloat {
        1620
    }

    private var defaultScreenHeight: CGFloat {
        2160
    }

    var principalSize: CGFloat {
        height > width ? width : height
    }

    func proportionalHeight(with sizeHeight: CGFloat) -> CGFloat {
        let ratio: CGFloat = sizeHeight / defaultScreenHeight

        if width > height {
            // Landscape
            return width * ratio
        } else {
            // Portrait
            return height * ratio
        }
    }

    func proportionalWidth(with sizeWidth: CGFloat) -> CGFloat {
        let ratio: CGFloat = sizeWidth / defaultScreenWidth

        if width > height {
            // Landscape
            return height * ratio
        } else {
            // Portrait
            return width * ratio
        }
    }
    
    var cgRect: CGRect {
        CGRect(origin: .zero, size: self)
    }

    var aspectRatio: CGFloat {
        height / width
    }
}

extension UIScreen {
    var portraitSize: CGSize {
        if bounds.size.width > bounds.size.height {
            // Landscape
            return CGSize(width: bounds.size.height,
                          height: bounds.size.width)
        } else {
            // Portrait
            return CGSize(width: bounds.size.width,
                          height: bounds.size.height)
        }
    }

    var landscapeSize: CGSize {
        if bounds.size.width > bounds.size.height {
            // Landscape
            return CGSize(width: bounds.size.width,
                          height: bounds.size.height)
        } else {
            // Portrait
            return CGSize(width: bounds.size.height,
                          height: bounds.size.width)
        }
    }


    var portraitWidth: CGFloat {
        if bounds.size.width > bounds.size.height {
            // Landscape
            return bounds.size.height
        } else {
            // Portrait
            return bounds.size.width
        }
    }

    var portraitHeight: CGFloat {
        if bounds.size.width > bounds.size.height {
            // Landscape
            return bounds.size.width
        } else {
            // Portrait
            return bounds.size.height
        }
    }

    var portraitAspectRatio: CGFloat {
        portraitHeight / portraitWidth
    }
}
