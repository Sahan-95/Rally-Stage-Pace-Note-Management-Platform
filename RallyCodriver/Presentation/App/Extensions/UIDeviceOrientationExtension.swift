// Copyright ©2023 Rally Solutions. All rights reserved.

import UIKit
import SwiftUI

extension UIDeviceOrientation {
    func canvasPageSize(with geometryProxy: GeometryProxy) -> CGFloat {
        let pageHeight = max(geometryProxy.size.height, geometryProxy.size.width) + (geometryProxy.safeAreaInsets.bottom / 2)
        return pageHeight
    }

    var simpleOrientation: SimpleOrientation {
        var orientation: SimpleOrientation
        switch self {
            case .unknown, .faceUp, .faceDown:
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                    orientation = windowScene.interfaceOrientation.isPortrait ? .portrait : .landscape
                } else {
                    orientation = .portrait
                }
            case .portrait, .portraitUpsideDown:
                orientation = .portrait
            case .landscapeRight, .landscapeLeft:
                orientation = .landscape
            @unknown default:
                orientation = .portrait
        }

        return orientation
    }
}

public enum SimpleOrientation: CaseIterable, Comparable, Codable {
    case portrait
    case landscape

    var rawValue: String {
        switch self {
            case .portrait: return .portrait
            case .landscape: return .landscape
        }
    }
    
    var orientationMask: UIInterfaceOrientationMask {
        switch self {
            case .portrait: return .portrait
            case .landscape: return .landscape
        }
    }
    
    var interfaceOrientation: UIInterfaceOrientation {
        switch self {
            case .portrait: return .portrait
            case .landscape: return .landscapeRight
        }
    }
    
    var deviceOrientation: UIDeviceOrientation {
        switch self {
            case .portrait: return .portrait
            case .landscape: return .landscapeRight
        }
    }
}
