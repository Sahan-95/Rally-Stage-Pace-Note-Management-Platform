// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI

@MainActor
class HomeState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol
    @Injected private var saveRallyOnActionUseCase: SaveRallyOnActionUseCaseProtocol
    @Injected private var loadRallyOnActionUseCase: LoadRallyOnActionUseCaseProtocol
    @Injected private var activeFileUseCase: ActiveFileUseCaseProtocol
    @Injected private var getDocumentDataUseCase: GetDocumentDataUseCaseProtocol
    @Injected private var updateRallyOnActionUseCase: UpdateRallyOnActionUseCaseProtocol
    @Injected private var saveCodriverProfileUseCase: SaveCodriverProfileUseCaseProtocol

    // MARK: - Published properties
    @Published var activeDocuments: [ActiveDocumentViewData] = []
    @Published var rallyOnAction: RallyOnActionData?
    @Published var showMessageBanner: Bool = false
    @Published var showPopup: Bool = false
    @Published var codriverLogo: URL?
    @Published var showPdf: Bool = false
    @Published var showImage: Bool = false
    @Published var showSubscription: Bool = false
    @Published var showCloudNotAvailable: Bool = false
    
    // MARK: - Public properties -
    var messageBannerData: MessageBannerView.BannerData?
    var popupType: PopupType?
    var foldersState: FoldersState = .init(foldersOriginType: .codriver,
                                           foldersViewerType: .viewer)
    var dataToShow: (String, URL, Int?)?

    // MARK: - Private properties -
    private var navigationRouter: NavigationRouter?
    private let purchaseManager = PurchaseManager.shared
    private let versionMonitor = CheckUpdate.shared

    @MainActor private var cloudManager = CloudManager.shared
    
    // MARK: - Notification Center -
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    init() {
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(onArchivesUpdated),
                                               name: Notification.notificationArchiveUpdated,
                                               object: nil)

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(onArchivesChanged),
                                               name: Notification.notificationArchiveChanged,
                                               object: nil)

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(onPdfClosed),
                                               name: Notification.notificationPdfClosed,
                                               object: nil)
    }

    @objc func onPdfClosed(_ notification: Notification) {
        if let userInfo = notification.userInfo as? [String: Any],
           let closedPDFURL = userInfo[Constants.pdfURLKey] as? URL,
           let closedPageNumber = userInfo[Constants.pdfClosedPageNumberKey] as? Int {
            Task { [weak self] in
                await self?.savePagePDF(url: closedPDFURL,
                                        pageNumber: closedPageNumber)
            }
        }
    }

    @objc func onArchivesUpdated() {
        loadActiveArchivesData()
        updateRallyOnAction()
    }

    @objc func onArchivesChanged(_ notification: Notification) {
        if let userInfo = notification.userInfo as? [String: Any],
           let sourceURL = userInfo[Notification.keyNotificationFromURL] as? URL,
           let destinationURL = userInfo[Notification.keyNotificationToURL] as? URL {
            activeFileUseCase.update(sourceURL,
                                     with: destinationURL)

            if rallyOnAction != nil {
                updateRallyOnActionUseCase.update(sourceURL,
                                                  with: destinationURL)
            }

            onArchivesUpdated()
        }
    }

    // MARK: - Public functions -
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
        updateRallyOnAction()
        updateCodriverLogo()
        loadActiveArchivesData()
        checkCloudAvailableStatus()
        checkAppStoreVersion()
    }

    func onOpenSelectedDocument(_ documentUrl: URL, _ fileType: FileType, _ numPage: Int? = nil) {
        if fileType.isRcFile {
            navigateToSelectedDocument(documentUrl)
        } 
        else {
            Task {
                let url = try await cloudManager.absoluteCloudPath(documentUrl)
                
                if fileType.isPDF {
                    guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return }
                    components.scheme = "shareddocuments"
                    guard let newURL = components.url else { return }
                    
                    if UIApplication.shared.canOpenURL(newURL) {
                        await UIApplication.shared.open(newURL)
                    }
                }
                else if fileType.isImage {
                    dataToShow = ("\(url.lastPathComponent)", url, numPage)
                    showImage = true
                }
            }
        }
    }

    // MARK: - Private functions -
    private func loadDocument(_ documentUrl: URL) async -> DocumentData? {
        await getDocumentDataUseCase.document(for: documentUrl)
    }

    private func navigateToDocument(_ document: DocumentData) {
        navigationRouter?.push(to: .document,
                               with: [.document: document])
    }

    private func showMessage(_ data: MessageBannerView.BannerData) {
        messageBannerData = data
        showMessageBanner = true
    }

    private func onShowPopup(_ type: PopupType) {
        popupType = type
        showPopup = true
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

    private func navigateToSelectedDocument(_ documentUrl: URL) {
        Task { [weak self] in
            guard let document = await self?.loadDocument(documentUrl) else {
                self?.showMessage(.init(title: .msgFoldersLoadDocumentTitle,
                                        detail: .msgFoldersLoadDocumentError,
                                        type: .info))
                return
            }

            self?.navigateToDocument(document)
        }
    }

    private func savePagePDF(url: URL, pageNumber: Int ) async {
        let result = activeFileUseCase.existActiveDocument(url)
        switch result {
            case .success(_):
                activeFileUseCase.updatePdfPage(url, pageNumber)

            case .failure(_):
                break
        }
    }
}

// MARK: - Active Documents Extension -
extension HomeState {
    func onDeleteAllActiveDocuments() {
        onShowPopup(.removeAllActiveDocuments)
    }

    func onDeleteActiveFile(_ url: URL) {
        let result = activeFileUseCase.delete(url)
        switch result {
            case .success(let copied):
                if copied {
                    loadActiveArchivesData()
                    foldersState.onActiveDocumentDeleted()
                }
            case .failure(_):
                showMessage(.init(title: .documentActiveTitle,
                                  detail: .documentActiveError,
                                  type: .error))
        }
    }

    func onConfirmDeleteAllActiveDocuments() {
        activeFileUseCase.deleteAll()
        loadActiveArchivesData()
        foldersState.onActiveDocumentDeleted()
    }

    private func mapActiveDocumentViewData(from activeArchive: [ActiveArchive]) -> [ActiveDocumentViewData] {
        activeArchive.map { archive in
                .init(
                    id: archive.id,
                    url: archive.folderUrl,
                    title: archive.shortTitle,
                    typle: archive.type,
                    numPage: archive.numPage
                )
        }
    }

    private func loadActiveArchivesData() {
        switch activeFileUseCase.load() {
            case .success(let archives):
                activeDocuments = mapActiveDocumentViewData(from: archives)
            case .failure(_):
                activeDocuments = []
        }
    }
    
    private func checkCloudAvailableStatus() {
        if purchaseManager.hasUnlockedPro &&
            FileManager.default.ubiquityIdentityToken == nil
        {
            showMessage(.init(title: .alertTitle,
                              detail: .cloudNotAvailableAlert,
                              type: .error))
        }
    }
    
    private func checkAppStoreVersion() {
        versionMonitor.showUpdate(withConfirmation: true)
    }
}

// MARK: - Rally On Action Extension -
extension HomeState {
    func onRallyOnActionPressed() {
        if let rallyOnAction {
            folderNavigationTo(rallyOnAction: rallyOnAction.folderUrl)
        } else {
            onShowPopup(.selectRallyOnAction(rallyURL: nil))
        }
    }

    func onRallyOnActionChange() {
        // Remove last pathComponent because it's Rally content
        if let trimmedURL = rallyOnAction?.folderUrl?.deletingLastPathComponent() {
            onShowPopup(.selectRallyOnAction(rallyURL: getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: trimmedURL)))
        } else {
            onShowPopup(.selectRallyOnAction(rallyURL: nil))
        }
    }

    func onRallyOnActionChangeConfirm(_ rallyOnActionFolder: (any ArchiveProtocol)?) {
        defer { onPopupDismiss() }
        guard let selectedRally = rallyOnActionFolder as? FolderData else { return }

        let rallyOnActionUrlStack = getArchiveNavigationStackUseCase.navigationStackComponentsNames(for: selectedRally.url)

        guard let year = rallyOnActionUrlStack[safe: 0],
              let championship = rallyOnActionUrlStack[safe: 1],
              let rally = rallyOnActionUrlStack[safe: 2] else { return }

        changeRallyOnAction(
            .init(
                folderUrl: selectedRally.url,
                date: year,
                championship: championship,
                rally: rally
            )
        )
    }

    func onRallyOnActionRemove() {
        changeRallyOnAction(nil)
    }

    private func refreshRallyOnAction() {
        Task { [weak self] in
            if await self?.loadRallyOnActionUseCase.existsRallyOnAction() == false {
                self?.onRallyOnActionRemove()
            } else {
                self?.updateRallyOnAction()
            }
        }
    }

    private func updateRallyOnAction() {
        rallyOnAction = loadRallyOnActionUseCase.loadRallyOnAction()
    }

    private func changeRallyOnAction(_ rallyOnAction: RallyOnActionData?) {
        saveRallyOnActionUseCase.save(rallyOnAction)
        self.rallyOnAction = rallyOnAction
    }

    private func folderNavigationTo(rallyOnAction: URL?) {
        guard let destination = rallyOnAction else {
            return
        }

        foldersState.openInFolder(getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: destination))
    }
}
