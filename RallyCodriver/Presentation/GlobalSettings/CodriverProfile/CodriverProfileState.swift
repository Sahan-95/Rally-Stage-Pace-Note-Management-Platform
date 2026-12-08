// Copyright ©2023 Rally Innovation. All rights reserved.

import SwiftUI

@MainActor
class CodriverProfileState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var getSettingsUseCase: GetSettingsUseCaseProtocol
    
    // MARK: - Private properties
    private var navigationRouter: NavigationRouter?
    
    // MARK: - Published properties
    @Published var name: String = ""
    @Published var nameError: String?
    @Published var lastName: String = ""
    @Published var lastNameError: String?
    @Published var nickName: String = ""
    @Published var nickNameError: String?

    // MARK: - Initializers
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
    }
    
    // MARK: - Public functions
    func onBackPressed() {
        navigationRouter?.back()
    }
    
    // MARK: - Private functions
    private func navigateToSettings(_ settings: SettingsData) {
        navigationRouter?.push(to: .settings,
                               with: [settings])
    }
}

