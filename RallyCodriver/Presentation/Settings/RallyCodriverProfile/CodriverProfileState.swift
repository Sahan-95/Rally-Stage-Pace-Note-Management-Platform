// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

@MainActor
class CodriverProfileState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var saveCodriverProfileUseCase: SaveCodriverProfileUseCaseProtocol
    @Injected private var imageDataSource: ImageDataSourceProtocol

    // MARK: - Published properties
    @Published var name: String = ""
    @Published var nameError: String?
    @Published var lastName: String = ""
    @Published var lastNameError: String?
    @Published var nickName: String = ""
    @Published var nickNameError: String?
    @Published var selectedBirthDate: Date = .now
    @Published var codriverLogo: URL?
    @Published var codriverLogoUpdate: Bool?
    @Published var showMessageBanner: Bool = false

    // MARK: - Public properties
    var messageBannerData: MessageBannerView.BannerData?

    // MARK: - Private properties
    private var navigationRouter: NavigationRouter?

    // MARK: - Initializers
    func onViewAppear(router: NavigationRouter) {
        self.navigationRouter = router
        Task { [weak self] in
            await self?.loadData()
        }
    }
    
    // MARK: - Public functions
    func onBack() {
        navigationRouter?.back()
    }

    func onSaveProfilePressed() {
        updateProfileInfo()
    }
    
    func onLogoChange(_ codriverLogo: URL?) {
        guard let codriverLogo else { return }
        self.codriverLogo = codriverLogo
    }
    
    func onLogoRemoveActionPressed() {
        self.codriverLogo = nil
        self.codriverLogoUpdate = true
    }
    
    // MARK: - Private functions
    private func showMessage(_ data: MessageBannerView.BannerData) {
        messageBannerData = data
        showMessageBanner = true
    }

    private func updateProfileInfo() {
        var codriverProfile = CodriverProfileData()
        
        codriverProfile.name = name
        codriverProfile.lastName = lastName
        codriverProfile.nickname = nickName
        codriverProfile.birthDate = selectedBirthDate

        Task { [weak self] in
            if (self?.codriverLogoUpdate == true) {
                var imageSavedURL: URL? = nil
                if let codriverLogo = self?.codriverLogo {
                    imageSavedURL = await self?.imageDataSource.saveLogoImage(codriverLogo)
                } else {
                    await self?.imageDataSource.deleteLogoImage()
                }
                codriverProfile.imageURL = imageSavedURL
                self?.codriverLogoUpdate = false
            }
            else {
                codriverProfile.imageURL = self?.codriverLogo
            }

            await self?.saveCodriverProfileUseCase.save(codriverProfile)

            self?.showMessage(
                .init(
                    title: .msgCodriverProfileTitle,
                    detail: .msgCodriverProfileSuccess,
                    type: .success
                )
            )
        }
    }
    
    private func loadData() async {
        guard let codriverProfile = await self.saveCodriverProfileUseCase.loadCodriverProfile() else {
            return
        }

        name = codriverProfile.name ?? ""
        lastName = codriverProfile.lastName ?? ""
        nickName = codriverProfile.nickname ?? ""
        selectedBirthDate = codriverProfile.birthDate ?? .now
        codriverLogo = codriverProfile.imageURL
        
        codriverLogoUpdate = false
    }
}
