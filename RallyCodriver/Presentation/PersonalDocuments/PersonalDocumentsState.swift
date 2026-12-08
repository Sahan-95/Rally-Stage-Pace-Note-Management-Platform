// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI

@MainActor
class PersonalDocumentsState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var saveCodriverProfileUseCase: SaveCodriverProfileUseCaseProtocol

    // MARK: - Published properties
    @Published var showMessageBanner: Bool = false
    @Published var showPopup: Bool = false
    @Published var codriverLogo: URL?

    // MARK: - Public properties
    var foldersState: FoldersState = .init(foldersOriginType: .personal,
                                           foldersViewerType: .viewer)
    var messageBannerData: MessageBannerView.BannerData?
    var popupType: PopupType?

    // MARK: - Private properties
    private var navigationRouter: NavigationRouter?


    // MARK: - Public functions
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
        updateCodriverLogo()
    }

    // MARK: - Private functions
    private func showMessage(_ data: MessageBannerView.BannerData) {
        messageBannerData = data
        showMessageBanner = true
    }

    private func onPopupDismiss() {
        popupType = nil
    }

    private func updateCodriverLogo() {
        Task { [weak self] in
            guard let codriverProfile = await self?.saveCodriverProfileUseCase.loadCodriverProfile() else { return }
            self?.codriverLogo = codriverProfile.imageURL
        }
    }
}
