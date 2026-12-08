// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

@MainActor
class GlobalSettingsState: ObservableObject {
    @Injected private var saveCodriverProfileUseCase: SaveCodriverProfileUseCaseProtocol

    // MARK: - Published properties
    @Published var settingOptionSelected: GlobalSettingsOptions?
    @Published var codriverLogo: URL?
    
    // MARK: - Private properties
    private var navigationRouter: NavigationRouter?


    // MARK: - Public functions
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
        updateCodriverLogo()
    }

    func onBackPressed() {
        navigationRouter?.back()
    }

    func onSelectedSettingsOption(_ option: GlobalSettingsOptions) {
        switch option {
            case .appSettings:
                onCodriverAppPressed()

            case .profile:
                onProfilePressed()

            case .defaultNotebook:
                onDefaultNotebookPressed()
            
            case .trash:
                onTrashPressed()
        }
    }

    func isSelectedSetting(_ option: GlobalSettingsOptions) -> Bool {
        settingOptionSelected == option
    }
    
    func onCodriverAppPressed() {
        navigationRouter?.push(to: .appSettings)
    }
    
    func onProfilePressed() {
        navigationRouter?.push(to: .profile)
    }
    
    func onDefaultNotebookPressed() {
        navigationRouter?.push(to: .templateSettings)
    }
        
    func onTrashPressed() {
        navigationRouter?.push(to: .trash)
    }
    
    // MARK: - Private functions
    private func updateCodriverLogo() {
        Task { [weak self] in
            guard let codriverProfile = await self?.saveCodriverProfileUseCase.loadCodriverProfile() else { return }
            self?.codriverLogo = codriverProfile.imageURL
        }
    }
}

