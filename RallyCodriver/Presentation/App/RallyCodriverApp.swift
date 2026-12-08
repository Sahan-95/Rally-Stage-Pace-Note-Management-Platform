// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack

@main
struct RallyCodriverApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
//    private let navigationRouter = NavigationRouter(navStack: NavigationStackCompat())
    @StateObject private var navigationRouter = NavigationRouter(navStack: NavigationStackCompat())

    @StateObject
    private var purchaseManager = PurchaseManager.shared
    private var versionMonitor = CheckUpdate.shared
    private var cloudManager = CloudManager.shared
    
    init() {
        AppContainer.shared.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            RallyCodriverAppView()
                .environmentObject(appDelegate)
                .environmentObject(navigationRouter)
                .environmentObject(purchaseManager)
                .task {
                    await purchaseManager.updatePurchasedProducts()
                }
                .environmentObject(versionMonitor)
                .environmentObject(cloudManager)
        }
    }
}

struct RallyCodriverAppView: View {
    @EnvironmentObject private var appDelegate: AppDelegate
    @EnvironmentObject private var navigationRouter: NavigationRouter
//    private let state = SplashState()
    @StateObject private var state = SplashState()

    var body: some View {
        GeometryReader { geometryProxy in
            NavigationStackView(navigationStack: navigationRouter.navStack) {
                SplashView(state: state)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
            DispatchQueue.main.async {
                appDelegate.updateIfAvailableLockOrientation(with: UIDevice.current.orientation)
            }
        }
    }
}
