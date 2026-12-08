// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

@MainActor
class SettingsTemplateState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var getSettingsUseCase: GetSettingsUseCaseProtocol
    @Injected private var deleteSettingsUseCase: DeleteSettingsUseCaseProtocol
    @Injected private var getRootFoldersUseCase: GetRootFoldersUseCaseProtocol
    
    // MARK: - Published properties
    @Published var templateSelected: GlobalSettingsOptions?
    @Published var settingsTemplates: [SettingsData] = []
    @Published var showMessageBanner: Bool = false
    @Published var activeFavoriteIndex: Int? = nil

    // MARK: - Public properties
    var messageBannerData: MessageBannerView.BannerData?
    
    // MARK: - Private properties
    private var navigationRouter: NavigationRouter?

    private var defaultSettings: SettingsData? {
        settingsTemplates.first { isDefaultTemplate($0) }
    }

    // MARK: - Initializers
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
        loadTemplates()
    }

    // MARK: - Public functions
    func onBackPressed() {
        navigationRouter?.back()
    }

    func isDefaultTemplate(_ settings: SettingsData) -> Bool {
        getSettingsUseCase.isDefaultSettings(settings)
    }

    func onNewSettingsPressed() {
        guard let defaultSettings = defaultSettings else {
            return
        }

        var settingsCopy = defaultSettings
        settingsCopy.id = .init()
        settingsCopy.creationDate = nil
        settingsCopy.modificationDate = nil
        settingsCopy.version = Versions.settings
        settingsCopy.name = ""
        settingsCopy.filename = nil
        settingsCopy.fileUrl = nil

        navigateToSettings(settingsCopy)
    }

    func onSettingsTemplatePressed(_ settings: SettingsData) {
        if !isDefaultTemplate(settings) {
            navigateToSettings(settings)
        }
    }

    func onCopySettings(_ settings: SettingsData) {
        var settingsCopy = settings
        settingsCopy.id = .init()
        settingsCopy.creationDate = nil
        settingsCopy.modificationDate = nil
        settingsCopy.version = Versions.settings
        settingsCopy.name = ""
        settingsCopy.filename = nil
        settingsCopy.fileUrl = nil

        navigateToSettings(settingsCopy)
    }
    
    func onAddFavoritePressed(_ isFavorite: Bool, _ settings: SettingsData) {
        if let index = settingsTemplates.firstIndex(where: { $0.id == settings.id }) {
            if let activeIndex = activeFavoriteIndex, activeIndex != index {
                settingsTemplates[activeIndex].isFavorite = false
            }

            settingsTemplates[index].isFavorite = isFavorite
            if let url = settingsTemplates[index].fileUrl, isFavorite {
                getSettingsUseCase.saveFavoriteSettings(filename: url.lastPathComponent)
            }

            activeFavoriteIndex = isFavorite ? index : nil
            if isFavorite {
                loadTemplates()
            } else {
                getSettingsUseCase.deleteFavoriteSetting()
            }
        }
    }

    func onDeleteSettings(_ settings: SettingsData) {
        Task { [weak self] in
            if await self?.deleteSettingsUseCase.delete(settings: settings) == true {
                self?.loadTemplates()
                self?.showMessage(.init(title: .msgSettingsTemplatesDeleteTitle,
                                        detail: .msgSettingsTemplatesDeleteSuccess,
                                        type: .success))
            } else {
                self?.showMessage(.init(title: .msgSettingsTemplatesDeleteTitle,
                                        detail: .msgSettingsTemplatesDeleteError,
                                        type: .error))
            }
        }
    }

    // MARK: - Private functions
    private func loadTemplates() {
        Task { [weak self] in
            var templates = await self?.getSettingsUseCase.allSettingsData() ?? []
            let url = self?.getSettingsUseCase.getFavoriteSetting()
            if let url = url {
                if let index = templates.firstIndex(where: { $0.fileUrl?.lastPathComponent == url }) {
                    templates[index].isFavorite = true
                }
            }
            self?.settingsTemplates = templates
        }
    }

    private func loadLocalTemplates() {
        Task { [weak self] in
            var templates = await self?.getSettingsUseCase.allSettingsData() ?? []
            let url = self?.getSettingsUseCase.getFavoriteSetting()
            if let url = url {
                if let index = templates.firstIndex(where: { $0.fileUrl?.lastPathComponent == url }) {
                    templates[index].isFavorite = true
                }
            }
            self?.settingsTemplates = templates
        }
    }
        
    private func navigateToSettings(_ settings: SettingsData) {
        navigationRouter?.push(to: .settings,
                               with: [.settingsTemplate: settings])
    }

    private func showMessage(_ data: MessageBannerView.BannerData) {
        messageBannerData = data
        showMessageBanner = true
    }
}
