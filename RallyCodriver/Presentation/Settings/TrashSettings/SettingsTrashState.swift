// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

@MainActor
class SettingsTrashState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var getTrashArchivesUseCase: GetTrashArchivesUseCaseProtocol
    @Injected private var deleteArchiveUseCase: DeleteArchiveUseCaseProtocol
    @Injected private var moveArchiveUseCase: MoveArchiveUseCaseProtocol
    @Injected private var trashRepository: TrashRepositoryProtocol
    @Injected private var activeFileUseCase: ActiveFileUseCaseProtocol
    @Injected private var deleteTrashUseCase: DeleteTrashUseCaseProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol
    @Injected private var restoreTrashArchivesUseCase: RestoreTrashArchivesUseCaseProtocol

    // MARK: - Published properties
    @Published var archives: [TrashArchive] = []
    @Published var showMessageBanner: Bool = false
    @Published var showPopup: Bool = false
    @Published var activeFavoriteIndex: Int? = nil

    // MARK: - Public properties -
    var messageBannerData: MessageBannerView.BannerData?
    var popupType: PopupType?

    // MARK: - Private properties -
    private var navigationRouter: NavigationRouter?

    // MARK: - Initializers -
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
        loadTrashArchives()
    }

    // MARK: - Public functions -
    func onBackPressed() {
        navigationRouter?.back()
    }

    func onRestoreArchive(_ archive: TrashArchive) {
        Task { [weak self] in
            let result = await self?.restoreTrashArchivesUseCase.restoreArchive(from: archive.trashUrl,
                                                                                to: archive.originalUrl)
            switch result {
                case .success(_):
                    self?.loadTrashArchives()
                    self?.showMessage(
                        .init(title: .msgFoldersMoveTitle,
                              detail: .msgTrashRestoreSuccess,
                              type: .success)
                    )

                default:
                    self?.showMessage(
                        .init(title: .msgFoldersMoveTitle,
                              detail: .msgFoldersMoveError,
                              type: .error)
                    )
            }
        }
    }

    func onDeleteArchive(_ archive: TrashArchive) {
        showPopup(
            .removeTrashArchive(archive: archive)
        )
    }

    func emptyTrashPressed() {
        showPopup(
            .removeTrash
        )
    }

    func onConfirmDelete(archive: TrashArchive) {
        Task { [weak self] in
            if case .success(let result) = await self?.deleteTrashUseCase.delete(archive), result {
                self?.showMessage(.init(title: .msgFoldersDeleteFileTitle,
                                        detail: .msgFoldersDeleteFileSuccess,
                                        type: .success))
                self?.loadTrashArchives()
            } else {
                self?.showMessage(.init(title: .msgFoldersDeleteFileTitle,
                                        detail: .msgFoldersDeleteFileError,
                                        type: .error))
            }

            self?.onPopupDismiss()
        }
    }

    func onConfirmEmptyTrash() {
        Task { [weak self] in
            await self?.deleteTrashUseCase.deleteAll()
            self?.loadTrashArchives()
            self?.onPopupDismiss()
        }
    }

    // MARK: - Private functions -
    private func loadTrashArchives() {
        Task { [weak self] in
            self?.archives = await self?.getTrashArchivesUseCase.getTrashArchives() ?? []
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

    private func showPopup(_ type: PopupType) {
        popupType = type
        showPopup = true
    }

    private func onPopupDismiss() {
        popupType = nil
    }
}
