// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

@MainActor
final class MainState: ObservableObject {
    // MARK: - Published properties
    @Published var tabSelected: MainTabItem = .home

    // MARK: - Public properties
    let homeState = HomeState()
    let personalDocumentsState = PersonalDocumentsState()
    let settingsState = GlobalSettingsState()

    // MARK: - Private properties
    private var navigationRouter: NavigationRouter?

    // MARK: - Public functions
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
    }
}
