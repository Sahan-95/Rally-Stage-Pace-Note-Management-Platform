// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack

struct SplashView: View {
    // MARK: - View objects
    @EnvironmentObject private var appDelegate: AppDelegate
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: SplashState

    // MARK: - View body
    var body: some View {
        ZStack(alignment: .center) {
            Image.imageSplashBack
                .resizable()
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .edgesIgnoringSafeArea(.all)
            
            logosView
        }
        .onAppear {
            state.onViewAppear(router: navigationRouter)
        }
    }

    private var logosView: some View {
        VStack(spacing: fixedWindowSize.proportionalHeight(with: .itemsSpacing)) {
            Image.iconAppLogo
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: fixedWindowSize.proportionalHeight(with: .iconHeight))
            Image.imageLogo
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: fixedWindowSize.proportionalHeight(with: .logoHeight))
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let itemsSpacing: CGFloat = 120
    static let iconHeight: CGFloat = 250
    static let logoHeight: CGFloat = 206
}

// MARK: - View previews
struct SplashView_Previews: PreviewProvider {
    static var previews: some View {
        SplashView(state: SplashState())
            .environmentObject(AppDelegate())
            .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
    }
}
