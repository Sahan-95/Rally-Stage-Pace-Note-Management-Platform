// Copyright ©2023 Rally Innovation. All rights reserved.

import UIKit
//import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate, ObservableObject {
    private var orientationLock = UIInterfaceOrientationMask.portrait {
        didSet {
            if #available(iOS 16, *) {
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   var topController = windowScene.windows.first?.rootViewController {
                    while let presentedViewController = topController.presentedViewController {
                        topController = presentedViewController
                    }
                    topController.setNeedsUpdateOfSupportedInterfaceOrientations()
                    windowScene.requestGeometryUpdate(.iOS(interfaceOrientations: orientationLock))
                }
            } else {
                switch orientationLock {
                    case .landscapeLeft:
                        UIDevice.current.setValue(UIInterfaceOrientation.landscapeLeft.rawValue, forKey: "orientation")

                    case .landscapeRight:
                        UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")

                    case .portraitUpsideDown:
                        UIDevice.current.setValue(UIInterfaceOrientation.portraitUpsideDown.rawValue, forKey: "orientation")

                    default:
                        UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
                }

                UIViewController.attemptRotationToDeviceOrientation()
            }
        }
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Disable shake gesture to edit
        application.applicationSupportsShakeToEdit = false
        //FirebaseApp.configure()
        return true
    }

     func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
         switch orientationLock {
             case .landscape, .landscapeLeft, .landscapeRight:
                 if UIApplication.shared.statusBarOrientation == .landscapeRight {
                     UIInterfaceOrientationMask.landscapeRight
                 } else {
                     UIInterfaceOrientationMask.landscapeLeft
                 }

             default:
                 if UIApplication.shared.statusBarOrientation == .portraitUpsideDown {
                     UIInterfaceOrientationMask.portraitUpsideDown
                 } else {
                     UIInterfaceOrientationMask.portrait
                 }
         }
     }
}

extension AppDelegate {
    func lockOrientation(to orientation: UIInterfaceOrientationMask) {
        orientationLock = orientation
    }

    func updateIfAvailableLockOrientation(with orientation: UIDeviceOrientation) {
        orientationLock = switch orientationLock {
            case .landscape, .landscapeLeft, .landscapeRight:
                if orientation == .landscapeRight {
                    UIInterfaceOrientationMask.landscapeRight
                } else {
                    UIInterfaceOrientationMask.landscapeLeft
                }

            default:
                if orientation == .portraitUpsideDown {
                    UIInterfaceOrientationMask.portraitUpsideDown
                } else {
                    UIInterfaceOrientationMask.portrait
                }
        }
    }
}
