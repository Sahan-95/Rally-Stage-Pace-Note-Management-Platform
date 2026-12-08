// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum FolderOriginType {
    case personal
    case codriver
}

enum FolderViewerType {
    case viewer
    case selectFolder
    case selectFileRC
    case selectFile
    case selectRally
}

@MainActor
class FoldersState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var getRootFoldersUseCase: GetRootFoldersUseCaseProtocol
    @Injected private var createFolderUseCase: CreateFolderUseCaseProtocol
    @Injected private var deleteArchiveUseCase: DeleteArchiveUseCaseProtocol
    @Injected private var getDocumentDataUseCase: GetDocumentDataUseCaseProtocol
    @Injected private var searchFilesUseCase: SearchFilesUseCaseProtocol
    @Injected private var getSettingsUseCase: GetSettingsUseCaseProtocol
    @Injected private var getSettingsDocument: GetSettingsUseCaseProtocol
    @Injected private var renameArchiveUseCase: RenameArchiveUseCaseProtocol
    @Injected private var copyArchiveUseCase: CopyArchiveUseCaseProtocol
    @Injected private var moveArchiveUseCase: MoveArchiveUseCaseProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol
    @Injected private var importFilesUseCase: ImportFilesUseCaseProtocol
    @Injected private var getStageInfoDefaultsUseCase: GetStageInfoDefaultsUseCaseProtocol
    @Injected private var addArchiveToActiveDocumentsUseCase: CopyArchiveUseCaseProtocol
    @Injected private var activeFileUseCase: ActiveFileUseCaseProtocol
    @Injected private var sendToTrashUseCase: SendToTrashUseCaseProtocol
    @Injected private var jsonDecoder: JSONDecoderProtocol
    @Injected private var archivesRepository: ArchivesRepositoryProtocol
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol
    

    // MARK: - Published properties
    @Published var archives: [any ArchiveProtocol] = []
    @Published var archivesNavigationStack: [any ArchiveProtocol] = []
    @Published var showMessageBanner: Bool = false
    @Published var showPopup: Bool = false
    @Published var showPdf: Bool = false
    @Published var showImage: Bool = false
    @Published var searchText: String = ""
    @Published var isSearching: Bool = false
    @Published var showImportFiles: Bool = false
    @Published var selectedFolder: FolderData? = nil
    @Published var selectedFile: FileData? = nil
    @Published var showSubscription: Bool = false
    @Published var showLoadingContent: Bool = false
    @Published var firstLoadContentFinished: Bool = false
    
#if RC_SUSCRIPTIONS
    @Published var validSubscription: Bool = false /// SubscriptionsView
#else
    @Published var validSubscription: Bool = true /// SubscriptionsView
#endif
    
    private var cloudManager = CloudManager.shared
    
    // Closure para solicitud de confirmación
    var requestOverwriteConfirmation: ((@escaping (Bool) -> Void) -> Void)?
    
    // MARK: - Public properties
    var messageBannerData: MessageBannerView.BannerData?
    var popupType: PopupType?
    var foldersOriginType: FolderOriginType
    var availableSettings: [SettingsData] = []
    var fileToOpen: FileData? = nil
    var dataToShow: (String, URL, Int?)?
    
    var isFileContextMenuAvailable: Bool {
        foldersViewerType == .viewer
    }

    var isFolderContextMenuAvailable: Bool {
        foldersViewerType == .viewer && folderMenuActions.isNotEmpty
    }

    var folderMenuActions: [ArchiveMenuAction] {
        switch folderType {
            case .year:
                return [ArchiveMenuAction.delete]

            case .championship:
                return [ArchiveMenuAction.rename, ArchiveMenuAction.delete]

            case .rally:
                return [ArchiveMenuAction.rename, ArchiveMenuAction.delete]

            case .folder:
                return ArchiveMenuAction.allFoldersActions

            default:
                return []
        }
    }

    var actionNewOptions: [FoldersViewerActionOption] {
        switch foldersOriginType {
            case .codriver: return FoldersViewerActionOption.allCases
            case .personal: return [FoldersViewerActionOption.importArchives]
        }
    }

    var isHeaderAvailable: Bool {
        switch foldersViewerType {
            case .viewer:
                return true

            default:
                return false
        }
    }

    var isActionOptionsAvailable: Bool {
        switch foldersViewerType {
            case .viewer:
                switch foldersOriginType {
                    case .codriver:
                        return !isSearching && archivesNavigationStack.count > 2

                    case .personal:
                        return !isSearching
                }

            default:
                return false
        }
    }

    var foldersStageData: StageData? {
        switch foldersOriginType {
            case .codriver:
                guard archivesNavigationStack.count >= 2,
                      let year = archivesNavigationStack[safe: 0]?.name,
                      let championship = archivesNavigationStack[safe: 1]?.name,
                      let rally = archivesNavigationStack[safe: 2]?.name else { return nil }

                return .init(
                    version: Versions.stageData,
                    year: year,
                    championship: championship,
                    rally: rally,
                    stageInfo: .init(
                        ratings: getStageInfoDefaultsUseCase.stageInfoRatings,
                        tyresElections: getStageInfoDefaultsUseCase.stageInfoTyresElections,
                        tyresPressuresAndTemperatures: getStageInfoDefaultsUseCase.stageInfoTyresPressuresAndTemperatures
                    )
                )

            case .personal:
                return nil
        }
    }

    var selectedFolderURL: URL? {
        if (foldersOriginType == .personal) && ((archivesNavigationStack.last == nil)) {
            return archivesRepository.rootPersonalDocumentFolderURL
        }

        return archivesNavigationStack.last?.url
    }

    // MARK: - Private properties
    private var navigationRouter: NavigationRouter?
    private var foldersViewerType: FolderViewerType
    private var onFolderOpen: ((FolderData?, Bool) -> Void)?
    private var onFileOpen: ((FileData?) -> Void)?
    private var isValidActionFolder: Bool {
        switch foldersViewerType {
            case .selectRally:
                return folderType == .rally

            default:
                return folderType == .folder
        }
    }


    // MARK: - Initializers
    init(foldersOriginType: FolderOriginType,
         foldersViewerType: FolderViewerType,
         defaultUrlFolder: URL? = nil,
         onFolderOpen: ((FolderData?, Bool) -> Void)? = nil,
         onFileOpen: ((FileData?) -> Void)? = nil) {
        self.foldersOriginType = foldersOriginType
        self.foldersViewerType = foldersViewerType
        self.onFolderOpen = onFolderOpen
        self.onFileOpen = onFileOpen

        if let defaultUrlFolder {
            openInFolder(defaultUrlFolder)
        } else {
            onFolderNavigationRoot()
        }
    }

    // MARK: - Public functions
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
        reloadFolderContent()
    }

    func onViewDisappear() {
        reloadFolderContent()
    }

    func onActionNewOptionPressed(_ action: FoldersViewerActionOption) {
        switch action {
            case .importArchives: onImportPressed()
            case .createDocument: onCreateNewDocumentPressed()
        }
    }

    func onCreateNewDocumentConfirm(with settings: SettingsData?) {
        availableSettings.removeAll()

        Task { [weak self] in
            guard let settingData = settings,
                  let stageData = self?.foldersStageData,
                  let folderURL = self?.archivesNavigationStack.last?.url else { return }

            self?.navigateToDocument(
                .init(fileUrl: folderURL,
                      stageData: stageData,
                      settingsData: settingData)
            )
        }
    }

    func onImportFilesSelected(_ urls: [URL]) {
        if urls.count > 0 {
            onImportConfirm(files: urls,
                            to: selectedFolderURL)
        }
    }

    func onImportConfirm(files: [URL], to destination: URL?) {
        defer { onPopupDismiss() }
        guard let destination else { return }

        Task { [weak self] in
            let result = await self?.importFilesUseCase.importFiles(files, to: destination)
            if result == true {
                self?.showMessage(.init(title: .msgFoldersImportTitle,
                                        detail: .msgFoldersImportSuccess,
                                        type: .success))
            } else {
                self?.showMessage(.init(title: .msgFoldersImportTitle,
                                        detail: .msgFoldersImportError,
                                        type: .error))
            }

            self?.reloadFolderContent()
        }
    }

    func onPerformSearch(_ query: String) {
        guard query.isNotEmpty else {
            isSearching = false
            reloadFolderContent()
            return
        }

        isSearching = true

        Task { [weak self] in
            switch self?.foldersOriginType {
                case .codriver:
                    self?.updateArchives(await self?.searchFilesUseCase.searchInRootFolder(query) ?? [])

                case .personal:
                    self?.updateArchives(await self?.searchFilesUseCase.searchInPersonalFolder(query) ?? [])

                default:
                    break
            }
        }
    }

    func onSearchClosePressed() {
        searchText = ""
        isSearching = false
        reloadFolderContent()
    }

    func onConfirmRename(archive: (any ArchiveProtocol)?, to name: String) {
        defer { onPopupDismiss() }
        guard let fromURL = archive?.url,
              name.isNotEmpty else { return }

        onConfirmRename(from: fromURL,
                        to: name)
    }

    func onConfirmCopy(archive: (any ArchiveProtocol)?, to destination: (any ArchiveProtocol)?, overwrite: Bool = false) {
        defer { onPopupDismiss() }
        guard let fromURL = archive?.url,
              let destinationURL = destination?.url else { return }
        
        Task {
            try await onConfirmCopy(
                from: fromURL,
                to: destinationURL,
                archive,
                overwrite)
        }
    }

    func onConfirmMove(archive: (any ArchiveProtocol)?, to destination: (any ArchiveProtocol)?, overwrite: Bool = false) {
        defer { onPopupDismiss() }
        guard let fromURL = archive?.url,
              let destinationURL = destination?.url else { return }

        Task {
            try await onConfirmMove(
                from: fromURL,
                to: destinationURL,
                archive,
                overwrite
            )
        }
    }

    func onFileToActiveDocument(archive: FileData) {
        onArchiveToActiveDocuments(archive: archive)
        onPopupDismiss()
    }

    func openInFolder(_ url: URL) {
        Task { [weak self] in
            let foldersNavigationStack = await self?.getArchiveNavigationStackUseCase.navigationStackComponents(for: url)
            if let foldersNavigationStack, foldersNavigationStack.count > 0 {
                self?.archivesNavigationStack.removeAll()
                foldersNavigationStack.forEach { componentFolder in
                    self?.archivesNavigationStack.append(componentFolder)
                    if let folder = self?.archivesNavigationStack.last as? FolderData {
                        self?.onFolderOpen?(folder, self?.isValidActionFolder ?? false)
                    }
                }

                self?.reloadFolderContent()
            }
        }
    }

    func onActiveDocumentDeleted() {
        reloadFolderContent()
    }

    // MARK: - Private functions
    private func showMessage(_ data: MessageBannerView.BannerData) {
        showMessageBanner = false
        messageBannerData = data
        showMessageBanner = true
    }

    private func onShowPopup(_ type: PopupType) {
        showPopup = false
        popupType = type
        showPopup = true
    }

    private func onPopupDismiss() {
        messageBannerData = nil
        popupType = nil
    }

    private func navigateToDocument(_ document: DocumentData) {
        onSearchClosePressed()
        navigationRouter?.push(to: .document,
                               with: [.document: document])
    }

    private func onCreateNewDocumentPressed() {
        Task { [weak self] in
            self?.availableSettings.removeAll()

            guard var settings = await self?.loadAvailableSettings(),
                  settings.isNotEmpty else {
                self?.showMessage(.init(title: .msgFoldersNewDocumentTitle,
                                        detail: .msgFoldersNewDocumentError,
                                        type: .error))
                return
            }

            if settings.count == 1 {
                self?.onCreateNewDocumentConfirm(with: settings.first)
            } else {
                let url = self?.getSettingsUseCase.getFavoriteSetting()
                if let url = url {
                    if let index = settings.firstIndex(where: { $0.fileUrl?.lastPathComponent == url }) {
                        let favoriteSetting = settings.remove(at: index)
                        settings.insert(favoriteSetting, at: 0)
                    }
                }
                self?.availableSettings = settings
                self?.popupType = .selectSettingsTemplate
                self?.showPopup = true
            }
        }
    }

    private func onImportPressed() {
        showImportFiles = true
    }

    private func onConfirmCopy(from source: URL, to destination: URL, _ archive: (any ArchiveProtocol)? = nil, _ overwrite: Bool = false) async throws {
        let destinationFile = destination.appendingPathComponent(source.lastPathComponent)
        
        do {
            // Comprobamos si el origen y destino son el mismo
            let relativeSourcePath = try await cloudManager.relativeCloudPath(source)
            let relativeDestinationPath = try await cloudManager.relativeCloudPath(destinationFile)
            if (relativeSourcePath == relativeDestinationPath) {
                return
            }
            
            // Continuamos resto casos
            let fileExists = (baseFileRepository.isDirectory(destinationFile)) ? try await cloudManager.existsFolder(at: relativeDestinationPath) : try await cloudManager.exists(at: relativeDestinationPath)
            
            if fileExists && overwrite {
                requestOverwriteConfirmation? { confirmed in
                    if confirmed {
                        self.performCopy(from: source, to: destination, true)
                    }
                }
            } else {
                performCopy(from: source, to: destination, false)
            }
        } catch {
            print("Failed to load Document file: \(error)")
            throw error
        }
    }
    
    private func performCopy(from source: URL, to destination: URL, _ overwrite: Bool) {
        Task { [weak self] in
            let result = await self?.copyArchiveUseCase.copy(from: source, to: destination, overwrite: overwrite)

            switch result {
                case .success(let copied):
                    if copied {
                        self?.showMessage(.init(title: .msgFoldersCopyTitle,
                                                detail: .msgFoldersCopySuccess,
                                                type: .success))
                        self?.reloadFolderContent()
                    }

                case .failure(let error):
                    switch error {
                        case .archiveAlreadyExists:
                            self?.showMessage(.init(title: .msgFoldersCopyTitle,
                                                    detail: .msgFoldersArchiveDuplicate,
                                                    type: .error))

                        case .otherError:
                            self?.showMessage(.init(title: .msgFoldersCopyTitle,
                                                    detail: .msgFoldersCopyError,
                                                    type: .error))
                    }

                case .none:
                    break
            }
        }
    }
    
    private func onConfirmMove(from source: URL, to destination: URL, _ archive: (any ArchiveProtocol)? = nil, _ overwrite: Bool = false) async throws {
        let destinationFile = destination.appendingPathComponent(source.lastPathComponent)
        
        do {
            // Comprobamos si el origen y destino son el mismo
            let relativeSourcePath = try await cloudManager.relativeCloudPath(source)
            let relativeDestinationPath = try await cloudManager.relativeCloudPath(destinationFile)
            if (relativeSourcePath == relativeDestinationPath) {
                return
            }
            
            // Continuamos resto casos
            let fileExists = (baseFileRepository.isDirectory(destinationFile)) ? try await cloudManager.existsFolder(at: relativeDestinationPath) : try await cloudManager.exists(at: relativeDestinationPath)
            
            if fileExists && overwrite {
                requestOverwriteConfirmation? { confirmed in
                    if confirmed {
                        self.performMove(from: source, to: destination, true)
                    }
                }
            } else {
                performMove(from: source, to: destination, false)
            }
        } catch {
            print("Failed to load Document file: \(error)")
            throw error
        }
    }
    
    private func performMove(from source: URL, to destination: URL, _ overwrite: Bool) {
        Task { [weak self] in
            let result = await self?.moveArchiveUseCase.move(from: source, to: destination, overwrite: overwrite)

            switch result {
                case .success(let moved):
                    if moved {
                        self?.showMessage(.init(title: .msgFoldersMoveTitle,
                                                detail: .msgFoldersMoveSuccess,
                                                type: .success))

                        NotificationCenter.default.post(name: Notification.notificationArchiveChanged,
                                                        object: nil,
                                                        userInfo: [Notification.keyNotificationFromURL: source,
                                                                   Notification.keyNotificationToURL: destination.appending(path: source.lastPathComponent)])

                        self?.reloadFolderContent()

                    }

                case .failure(let error):
                    switch error {
                        case .archiveAlreadyExists:
                            self?.showMessage(.init(title: .msgFoldersMoveTitle,
                                                    detail: .msgFoldersArchiveDuplicate,
                                                    type: .error))

                        case .otherError:
                            self?.showMessage(.init(title: .msgFoldersMoveTitle,
                                                    detail: .msgFoldersMoveError,
                                                    type: .error))
                    }

                case .none:
                    break
            }
        }
    }

    private func onConfirmRename(from source: URL, to name: String) {
        Task { [weak self] in
            let result = await self?.renameArchiveUseCase.rename(from: source, to: name)

            switch result {
                case .success(let archiveRenamed):
                    if archiveRenamed.isNotEmpty {
                        self?.showMessage(.init(title: .msgFoldersRenameTitle,
                                                detail: .msgFoldersRenameSuccess,
                                                type: .success))

                        if let archiveRenamedURL = URL(string: archiveRenamed) {
                            NotificationCenter.default.post(name: Notification.notificationArchiveChanged,
                                                            object: nil,
                                                            userInfo: [Notification.keyNotificationFromURL: source,
                                                                       Notification.keyNotificationToURL: archiveRenamedURL])
                        } else {
                            NotificationCenter.default.post(name: Notification.notificationArchiveUpdated,
                                                            object: nil)
                        }

                        self?.reloadFolderContent()
                    }

                case .failure(let error):
                    switch error {
                        case .archiveAlreadyExists:
                            self?.showMessage(.init(title: .msgFoldersRenameTitle,
                                                    detail: .msgFoldersArchiveDuplicate,
                                                    type: .error))

                        case .otherError:
                            self?.showMessage(.init(title: .msgFoldersRenameTitle,
                                                    detail: .msgFoldersRenameError,
                                                    type: .error))
                    }

                case .none:
                    break
            }
        }
    }

    private func onArchiveToActiveDocuments(archive: FileData) {
        Task { [weak self] in
                        
            let filetype: FileType = FileType(rawValue: archive.url.pathExtension)
            if (filetype == .rc) {
                do {
                    let data = try Data(contentsOf: archive.url)
                    let document = try jsonDecoder.decode(DocumentData.self, from: data)
                    let stagenum = document.stageData.coverData?.stageRuns.compactMap {
                        $0.num
                    }.joined(separator: "/") ?? ""
                    
                    if (!stagenum.isEmpty) {
                        let result = await self?.activeFileUseCase.save(
                            ActiveArchive(
                                id: archive.id,
                                folderUrl: archive.url,
                                date: archive.creationDate?.formattedDate ?? Date().formattedDate,
                                stageNum: stagenum,
                                type: archive.fileType
                            )
                        )
                        
                        switch result {
                            case .success(let added):
                                if added {
                                    NotificationCenter.default.post(name: Notification.notificationArchiveUpdated,
                                                                    object: nil)
                                    self?.reloadFolderContent()
                                }

                            case .failure(_):
                                self?.showMessage(.init(title: .documentActiveTitle,
                                                        detail: .documentActiveError,
                                                        type: .error))

                            case .none:
                                break
                        }
                    }
                    else {
                        let result = await self?.activeFileUseCase.save(
                            ActiveArchive(
                                id: archive.id,
                                folderUrl: archive.url,
                                date: archive.creationDate?.formattedDate ?? Date().formattedDate,
                                stageNum: nil,
                                type: archive.fileType
                            )
                        )
                        
                        switch result {
                            case .success(let added):
                                if added {
                                    NotificationCenter.default.post(name: Notification.notificationArchiveUpdated,
                                                                    object: nil)
                                    self?.reloadFolderContent()
                                }

                            case .failure(_):
                                self?.showMessage(.init(title: .documentActiveTitle,
                                                        detail: .documentActiveError,
                                                        type: .error))

                            case .none:
                                break
                        }
                    }
                    
                } catch {
                }
            }
            else {
                let result = await self?.activeFileUseCase.save(
                    ActiveArchive(
                        id: archive.id,
                        folderUrl: archive.url,
                        date: archive.creationDate?.formattedDate ?? Date().formattedDate,
                        stageNum: nil,
                        type: archive.fileType
                    )
                )
                
                switch result {
                    case .success(let added):
                        if added {
                            NotificationCenter.default.post(name: Notification.notificationArchiveUpdated,
                                                            object: nil)
                            self?.reloadFolderContent()
                        }

                    case .failure(_):
                        self?.showMessage(.init(title: .documentActiveTitle,
                                                detail: .documentActiveError,
                                                type: .error))

                    case .none:
                        break
                }
            }
        }
    }
}

// MARK: - Extension Folder
extension FoldersState {
    var folderType: FolderType {
        switch foldersOriginType {
            case .codriver:
                switch archivesNavigationStack {
                    case _ where archivesNavigationStack.isEmpty:
                        return .year

                    case _ where archivesNavigationStack.count == 1:
                        return .championship

                    case _ where archivesNavigationStack.count == 2:
                        return .rally

                    default:
                        return .folder
                }

            case .personal:
                return .folder
        }
    }

    var createFolderTitle: String {
        switch foldersOriginType {
            case .codriver:
                switch archivesNavigationStack {
                    case _ where archivesNavigationStack.isEmpty:
                        return .folderYear

                    case _ where archivesNavigationStack.count == 1:
                        return .folderChampionship

                    case _ where archivesNavigationStack.count == 2:
                        return .folderRally

                    default:
                        return .documentsFolder
                }

            case .personal:
                return .documentsFolder
        }
    }

    func onCreateFolderPressed() {
        switch folderType {
            case .year:
                popupType = .folderYearCreate

            default:
                popupType = .folderCreate
        }

        showPopup = true
    }

    func onConfirmCreate(folder folderName: String) {
        Task { [weak self] in
            guard let self = self else { return }
            // Check iCloud availability before proceeding
            if self.foldersOriginType == .codriver && !self.isCloudAvailable() {
                self.messageBannerData = MessageBannerView.BannerData(
                    title: String.alertTitle,
                    detail: String.cloudNotAvailableAlert,
                    type: .error
                )
                self.showMessageBanner = true
                self.onPopupDismiss()
                return
            }
            switch self.foldersOriginType {
                case .codriver:
                    var folderNameToCreate = folderName.trimmingCharacters(in: .whitespacesAndNewlines)
                    switch self.folderType {
                        case .championship, .rally: folderNameToCreate = folderName.uppercased()
                        default: break
                    }

                    guard let folderCreated = await self.createFolderUseCase.create(folder: folderNameToCreate,
                                                                                     at: self.archivesNavigationStack.last?.url) else {
                        return
                    }

                    if self.folderType == .rally {
                        await self.createFolderUseCase.createRallyRootFolders(folderCreated.url)
                    }

                case .personal:
                    let _ = await self.createFolderUseCase.createPersonal(folder: folderName,
                                                                           at: self.archivesNavigationStack.last?.url)

                default:
                    return
            }
            self.reloadFolderContent()
            self.onPopupDismiss()
        }
    }

    func onFolderTapped(_ folder: FolderData) {
        if canNavigateToFolder(folder) {
            showLoadingContent.toggle()
            Task { [weak self] in
                self?.archivesNavigationStack.append(folder)
                self?.reloadFolderContent()

                switch self?.foldersViewerType {
                    case .selectFolder:
                        self?.onFolderOpen?(folder, self?.isValidActionFolder ?? false)

                    default:
                        break
                }
            }
        } else {
            switch foldersViewerType {
                case .selectRally:
                    if folderType == .rally {
                        selectedFolder = folder
                        onFolderOpen?(folder, true)
                    }

                default:
                    break
            }
        }
    }

    func onFolderActionPressed(_ action: ArchiveMenuAction, _ folder: FolderData) {
        switch action {
            case .rename: onFolderRenamePressed(folder)
            case .move: onFolderMovePressed(folder)
            case .copy: onFolderCopyPressed(folder)
            case .delete: onFolderDeletePressed(folder)
            case .addActiveDocument: break
            case .removeActiveDocument: break
            case .share: break
        }
    }

    func onConfirmDelete(folder: FolderData) {
        Task { [weak self] in
            if case .success(let result) = await self?.sendToTrashUseCase.deleteArchiveMoveToTrash(folder.url,
                                                                                                   name: folder.name,
                                                                                                   type: folder.type), result {
                NotificationCenter.default.post(name: Notification.notificationArchiveUpdated,
                                                object: nil)

                self?.showMessage(.init(title: .msgFoldersDeleteFileTitle,
                                        detail: .msgFoldersDeleteFileSuccess,
                                        type: .success))

                self?.reloadFolderContent()

            } else {
                self?.showMessage(.init(title: .msgFoldersDeleteFileTitle,
                                        detail: .msgFoldersDeleteFileError,
                                        type: .error))
            }

            self?.onPopupDismiss()
        }
    }

    func onFolderNavigationRoot() {
        Task { [weak self] in
            self?.showLoadingContent.toggle()
            self?.archivesNavigationStack.removeAll()
            await self?.reloadRootContent()

            switch self?.foldersViewerType {
                case .selectFolder, .selectRally:
                    self?.onFolderOpen?(nil, false)

                default:
                    break
            }
            self?.showLoadingContent = false
        }
    }

    func onFolderNavigationStack(index: Int, _ archive: any ArchiveProtocol) {
        Task {
            showLoadingContent.toggle()
            archivesNavigationStack.removeSubrange(index + 1..<archivesNavigationStack.count)
            if archivesNavigationStack.isNotEmpty, let lastFolder = archivesNavigationStack.last {
                updateArchives(await getRootFoldersUseCase.loadFolder(lastFolder.url, withSubdirectories: false) ?? [])
                onFolderOpen?(lastFolder as? FolderData, isValidActionFolder)
            } else {
                onFolderNavigationRoot()
            }
            showLoadingContent = false
        }
    }

    // MARK: - Private functions
    private func updateArchives(_ archives: [any ArchiveProtocol]) {
        switch foldersViewerType {
            case .selectFileRC:
                self.archives = archives.compactMap {
                    if $0.type == .file, let file = $0 as? FileData {
                        return file.fileType == .rc ? $0 : nil
                    } else {
                        return $0
                    }
                }

            default:
                self.archives = archives
        }
    }

    private func reloadRootContent() async {
        switch foldersOriginType {
            case .codriver:
                updateArchives(await getRootFoldersUseCase.rootFolder() ?? [])

            case .personal:
                updateArchives(await getRootFoldersUseCase.rootPersonalFolder() ?? [])
        }
    }

    private func reloadFolderContent() {
        Task { [weak self] in
            if !(self?.showLoadingContent ?? false) { self?.showLoadingContent.toggle() }
            if let folder = self?.archivesNavigationStack.last {
                self?.updateArchives(await self?.getRootFoldersUseCase.loadFolder(folder.url, withSubdirectories: false) ?? [])
                self?.firstLoadContentFinished = false
            } else {
                // It's root folder
                await self?.reloadRootContent()
                self?.firstLoadContentFinished = true
            }
            self?.showLoadingContent = false
        }
    }

    private func navigateToSelectedDocument(_ documentUrl: URL) {
        Task { [weak self] in
            guard var document = await self?.loadDocument(documentUrl) else {
                self?.showMessage(.init(title: .msgFoldersLoadDocumentTitle,
                                        detail: .msgFoldersLoadDocumentError,
                                        type: .info))
                return
            }

            if self?.isSearching == true,
               let foldersStack = self?.getArchiveNavigationStackUseCase.navigationStackComponentsNames(for: documentUrl),
               let year = foldersStack[safe: 0],
               let championship = foldersStack[safe: 1],
               let rally = foldersStack[safe: 2] {
                document.stageData.year = year
                document.stageData.championship = championship
                document.stageData.rally = rally
                document.stageData.name = documentUrl.deletingPathExtension().lastPathComponent
            } else if let archivesNavigationStack = self?.archivesNavigationStack,
                      archivesNavigationStack.count >= 2,
                      let year = archivesNavigationStack[safe: 0]?.name,
                      let championship = archivesNavigationStack[safe: 1]?.name,
                      let rally = archivesNavigationStack[safe: 2]?.name {
                document.stageData.year = year
                document.stageData.championship = championship
                document.stageData.rally = rally
                document.stageData.name = documentUrl.deletingPathExtension().lastPathComponent
            }

            self?.navigateToDocument(document)
        }
    }

    private func loadDocument(_ documentUrl: URL) async -> DocumentData? {
        await getDocumentDataUseCase.document(for: documentUrl)
    }

    private func onFolderRenamePressed(_ folder: FolderData) {
        onShowPopup(.folderRename(folder: folder))
    }

    private func onFolderCopyPressed(_ folder: FolderData) {
        if validSubscription {
            onShowPopup(.folderCopy(folder: folder))
        }
        else {
            showSubscription.toggle()
        }
    }

    private func onFolderMovePressed(_ folder: FolderData) {
        onShowPopup(.folderMove(folder: folder))
    }

    private func onFolderDeletePressed(_ folder: FolderData) {
        Task {
            if await canDeleteFolder(folder) {
                onShowPopup(.folderDelete(folder: folder))
            }
            else {
                self.showMessage(.init(title: .msgDeleteFolderTitle,
                                       detail: .msgDeleteFolderError,
                                       type: .warning))
            }
        }
    }

    private func onActiveDocumentsPressed(_ folder: FolderData) {
        onShowPopup(.folderToActiveDocument(folder: folder))
    }

    private func canNavigateToFolder(_ folder: FolderData) -> Bool {
        switch foldersViewerType {
            case .selectRally:
                return folderType == .year || folderType == .championship

            default:
                return true
        }
    }
    
    private func canDeleteFolder(_ folder: FolderData) async -> Bool {
        do {
            let options: FileManager.DirectoryEnumerationOptions = [.skipsHiddenFiles]
            //options.insert(.skipsSubdirectoryDescendants)

            let relativePath = try await cloudManager.relativeCloudPath(folder.url)
            let contentFolder = try await cloudManager.loadFolder(at: relativePath,
                                                                  includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                                  options: options)
            
            // Si contentFolder está vacío, se puede eliminar la carpeta
            if contentFolder.isEmpty {
                return true
            }
            
            // Verifica si hay archivos (no directorios) en contentFolder
            for url in contentFolder {
                if !baseFileRepository.isDirectory(url) {
                    return false
                }
            }
            return true
        } catch {
            print("Error: \(error)")
            return false
        }

        /*
        guard let enumerator = FileManager.default.enumerator(at: folder.url,
                                                              includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                                                              options: options) else {
            return true
        }

        let contentFolder = enumerator.compactMap { $0 as? URL }
        for url in contentFolder {
            if !baseFileRepository.isDirectory(url) { return false }
        }
        return true*/
    }
}

// MARK: - Extension Files
extension FoldersState {
    func onFileTapped(_ file: FileData) {
        switch foldersViewerType {
            case .viewer:
                switch file.fileType {
                    case .rc:
                        navigateToSelectedDocument(file.url)

                    case .pdf:
                        fileToOpen = file
                        showPdf = true

                    case _ where file.fileType.isImage:
                        fileToOpen = file
                        showImage = true

                    case _ where file.fileType.isAudio:
                        break

                    case _ where file.fileType.isVideo:
                        break

                    default:
                        break
                }

            case .selectFile:
                selectedFile = file
                onFileOpen?(file)

            case .selectFileRC:
                if file.fileType == .rc {
                    selectedFile = file
                    onFileOpen?(file)
                }

            default: break
        }
    }

    func onFileActionPressed(_ action: ArchiveMenuAction, _ file: FileData) {
        switch action {
            case .rename: onFileRenamePressed(file)
            case .move: onFileMovePressed(file)
            case .copy: onFileCopyPressed(file)
            case .delete: onFileDeletePressed(file)
            case .addActiveDocument: onAddFileActiveDocumentsPressed(file)
            case .removeActiveDocument: onRemoveFileActiveDocumentsPressed(file)
            case .share: break
        }
    }

    func onConfirmDelete(file: FileData) {
        Task { [weak self] in
            if case .success(let result) = await self?.sendToTrashUseCase.deleteArchiveMoveToTrash(file.url,
                                                                                                   name: file.name,
                                                                                                   type: file.type), result {
                NotificationCenter.default.post(name: Notification.notificationArchiveUpdated,
                                                object: nil)

                self?.showMessage(.init(title: .msgFoldersDeleteFileTitle,
                                        detail: .msgFoldersDeleteFileSuccess,
                                        type: .success))

                self?.reloadFolderContent()
            } else {
                self?.showMessage(.init(title: .msgFoldersDeleteFileTitle,
                                        detail: .msgFoldersDeleteFileError,
                                        type: .error))
            }

            self?.onPopupDismiss()
        }
    }

    // MARK: - PRIVATE FUNCTIONS
    private func onFileRenamePressed(_ file: FileData) {
        var nameValidation: String? = nil
        if file.fileType == .rc {
            nameValidation = .regexStageName
        }

        onShowPopup(.fileRename(file: file, validation: nameValidation))
    }

    private func onFileCopyPressed(_ file: FileData) {
        if validSubscription {
            onShowPopup(.fileCopy(file: file))
        }
        else {
            showSubscription.toggle()
        }
    }

    private func onFileMovePressed(_ file: FileData) {
        onShowPopup(.fileMove(file: file))
    }

    private func onFileDeletePressed(_ file: FileData) {
        onShowPopup(.fileDelete(file: file))
    }

    private func onAddFileActiveDocumentsPressed(_ file: FileData) {
        onArchiveToActiveDocuments(archive: file)
    }

    private func onRemoveFileActiveDocumentsPressed(_ file: FileData) {
        switch activeFileUseCase.delete(file.url) {
            case .success(let result):
                if result {
                    NotificationCenter.default.post(name: Notification.notificationArchiveUpdated,
                                                    object: nil)
                    reloadFolderContent()
                }

            default: break
        }
    }
}

extension FoldersState {
    private func loadAvailableSettings() async -> [SettingsData] {
        await getSettingsUseCase.allSettingsData() ?? []
    }
}

// Helper to check iCloud availability
extension FoldersState {
    private func isCloudAvailable() -> Bool {
        return FileManager.default.ubiquityIdentityToken != nil
    }
}
