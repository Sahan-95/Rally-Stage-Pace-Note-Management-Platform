// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack

struct MainView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject private var state: MainState
    
    // MARK: - Private properties
    private var tabItems = MainTabItem.allCases
    
    // MARK: - Initializers
    init(state: MainState) {
        self.state = state
    }
    
    // MARK: - View body
    var body: some View {
        ZStack {
            Color.white
            VStack() {
                contentView(for: state.tabSelected)

                Spacer()
                
                MainTabbarView(tabItems: tabItems,
                               selected: $state.tabSelected)
            }
            .onAppear {
                state.onViewAppear(router: navigationRouter)
            }
        }
        .ignoresSafeArea(.keyboard)
    }
    
    private func contentView(for selected: MainTabItem) -> some View {
        switch selected {
            case .home:
                return HomeView(state: state.homeState).asAnyView
            case .documents:
                return PersonalDocumentsView(state: state.personalDocumentsState).asAnyView
            case .settings:
                return GlobalSettingsView(state: state.settingsState).asAnyView
        }
    }
}

// MARK: - View previews
struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                MainView(state: MainState())
            }
            .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
