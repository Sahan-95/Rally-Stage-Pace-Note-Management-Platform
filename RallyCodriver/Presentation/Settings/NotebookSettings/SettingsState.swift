// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import Combine

@MainActor
final class SettingsState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var saveSettingsUseCase: SaveSettingsUseCaseProtocol
    @Injected private var getSettingsUseCase: GetSettingsUseCaseProtocol
    @Injected private var saveDocumentUseCase: SaveDocumentUseCaseProtocol
    @Injected private var getSettingsDocument: GetSettingsUseCaseProtocol
    @Injected private var getNotebookSettingsUseCase: GetNotebookSettingsUseCaseProtocol

    // MARK: - Published properties
    @Published var notesModeSelected: NoteModeType = .N
    @Published var settingsTitle: String = ""
    @Published var settingsTemplateTitle: String = ""
    @Published var settingsNameError: String? = nil
    @Published var settingsTemplateNameError: String? = nil
    @Published var isSaveSettingsEnable: Bool = false
    @Published var isRestoreSettingsAvailable: Bool = true
    @Published var isSaveTemplateSettingsAvailable: Bool = false
    @Published var pageLines: Int = 5
    @Published var distanceUnits: DistanceUnitType
    @Published var notesSettingsModeN = NoteSettings(orientation: .portrait,
                                                     scrollType: .fullPage,
                                                     pageNumberAlignment: .bottomTrailing,
                                                     pageCounterType: .foward,
                                                     toolEraserType: .vector,
                                                     pageSettings: .init(),
                                                     toolsSettings: [],
                                                     magicButtonsSettings: [])
    @Published var notesSettingsModeR = NoteSettings(orientation: .portrait,
                                                     scrollType: .roll,
                                                     pageNumberAlignment: .bottomTrailing,
                                                     pageCounterType: .foward,
                                                     toolEraserType: .vector,
                                                     pageSettings: .init(),
                                                     toolsSettings: [],
                                                     magicButtonsSettings: [])
    @Published var notesSettingsModeP = NoteSettings(orientation: .portrait,
                                                     scrollType: .fullPage,
                                                     pageNumberAlignment: .bottomTrailing,
                                                     pageCounterType: .foward,
                                                     toolEraserType: .vector,
                                                     pageSettings: .init(),
                                                     toolsSettings: [],
                                                     magicButtonsSettings: [])
    
    @Published var isReadingLineSettingsAvailable: Bool = false
    @Published var showMessageBanner: Bool = false
    @Published var showMagicButtonEditor: Bool = false
    @Published var showTemplateNameTextView: Bool = false

    // MARK: - Public properties
    var messageBannerData: MessageBannerView.BannerData?
    var settingsType: SettingsType
    var settingsHeaderTitle: String {
        switch settingsType {
            case .fromGlobal:
                return String.globalSettings

            case .fromNotes:
                return String.notebookSettings
        }
    }
    var settingsHeaderDescription: String {
        switch settingsType {
            case .fromGlobal:
                return String.notebookSettings

            case .fromNotes:
                return document?.settingsData?.name ?? ""
        }
    }

    var alignmentValues: [SettingsOptionDropdownView<PageCounterAlignment>.Option] = []
    var lineValues: [SettingsOptionDropdownView<Int>.Option] = []
    var readingLineValues: [SettingsOptionDropdownView<Int>.Option] = []

    var canEditSettingsTitle: Bool {
        settingsType == .fromGlobal
    }

    // MARK: - Private properties
    private var cancellables = Set<AnyCancellable>()
    private var navigationRouter: NavigationRouter?
    private var document: DocumentData?
    private var settingsTemplate: SettingsData?
    private var loadedDate: Date?
    private var isLoadingSettings: Bool = true

    private var isSettingsTitleValid: Bool {
        settingsNameError = settingsNameValidation()
        return settingsNameError == nil
    }
    
    private var isSettingsTemplateTitleValid: Bool {
        settingsTemplateNameError = settingsTemplateNameValidation()
        return settingsTemplateNameError == nil
    }

    // MARK: - Public functions
    init(
        settingsType: SettingsType,
        document: DocumentData? = nil,
        settingsTemplate: SettingsData? = nil
    ) {
        isLoadingSettings = true
        self.settingsType = settingsType
        self.document = document
        self.settingsTemplate = settingsTemplate
        self.distanceUnits = settingsTemplate?.distanceUnitType ?? .km

        self.alignmentValues = getNotebookSettingsUseCase.originalPageCounterAlignments
        self.lineValues = getNotebookSettingsUseCase.originalAvailablesLinesNumber
        self.readingLineValues = getNotebookSettingsUseCase.originalReadingLinePosition
        
        setObservers()

        switch settingsType {
            case .fromGlobal:
                updateViewData(settingsTemplate)
                isRestoreSettingsAvailable = false

            case .fromNotes:
                updateViewData(document?.settingsData)
                isSaveSettingsEnable = true
                isRestoreSettingsAvailable = true
                isSaveTemplateSettingsAvailable = true
        }
    }
    
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
    }
    
    func onBackPressed() {
        navigationRouter?.back()
    }
    
    func onSaveSettingsPressed() {
        switch settingsType {
            case .fromGlobal:
                saveTemplateSettings()
            case .fromNotes:
                saveDocumentSettings()
        }
    }
    
    func onRestoreSettingsPressed() {
        Task { [weak self] in
            guard let defaultSettings = await self?.loadDefaultSettings() else {
                self?.showMessage(.init(title: .msgSettingsRestoreTitle,
                                        detail: .msgSettingsRestoreError,
                                        type: .error))
                return
            }

            self?.isLoadingSettings = true
            var settingsRestored = defaultSettings
            switch self?.settingsType {
                case .fromGlobal:
                    settingsRestored.id = self?.settingsTemplate?.id ?? .init()
                    settingsRestored.creationDate = self?.settingsTemplate?.creationDate
                    settingsRestored.modificationDate = self?.settingsTemplate?.modificationDate
                    settingsRestored.name = self?.settingsTemplate?.name ?? ""
                    settingsRestored.filename = self?.settingsTemplate?.filename
                    settingsRestored.fileUrl = self?.settingsTemplate?.fileUrl

                    self?.settingsTemplate = settingsRestored

                case .fromNotes:
                    settingsRestored.id = self?.document?.settingsData?.id ?? .init()
                    settingsRestored.creationDate = self?.document?.settingsData?.creationDate
                    settingsRestored.modificationDate = self?.document?.settingsData?.modificationDate
                    settingsRestored.name = self?.document?.settingsData?.name ?? ""
                    settingsRestored.filename = self?.document?.settingsData?.filename
                    settingsRestored.fileUrl = self?.document?.settingsData?.fileUrl

                    self?.document?.settingsData = settingsRestored

                default: break
            }

            self?.updateViewData(defaultSettings)
            self?.showMessage(.init(title: .msgSettingsRestoreTitle,
                                    detail: .msgSettingsRestoreSuccess,
                                    type: .success))
        }
    }
    
    func onSaveTemplateSettingsPressed() {
        createTemplateSettings()
    }
    
    func onNotesModeSelected() {
        updateAvailableReadingLines()
    }
    
    func isEnabledScrollType(_ scrollType: CanvasScrollType) -> Bool {
        switch scrollType {
            case .fullPage: return isEnabledFullPage()
            case .roll: return isEnabledRoll()
        }
    }
    
    func isDocumentWithImages() -> Bool {
        return (document?.noteData?.hasImages ?? false)
    }
    
    func onNotesSettingsUpdated() {
        switch notesModeSelected {
            case .N:
                updateScrollModeNSettings()
            case .R:
                updateScrollModeRSettings()
            case .P:
                updateScrollModeNSettings()
        }
        
        updateAvailableReadingLines()
    }

    func showMessageBanner(_ show: Bool) {
        showMessageBanner = show

        if !showMessageBanner {
            messageBannerData = nil
        }
    }
    
    func changeEraserType(eraserType: ToolEraserType, tools: Binding<[CanvasTool]>) {
        // Find the eraser tool index. The toolbar may contain different eraser types
        // (eraserTool, vectorEraserTool or eraserDropdownTool) so include them all.
        let indexToUpdate = tools.firstIndex {
            let t = $0.type.wrappedValue
            return t == .eraserTool || t == .vectorEraserTool || t == .eraserDropdownTool
        } ?? 0

        // Prepare replacement tool preserving user-specific selections (active state, id and selected size)
        let existingTool = tools[indexToUpdate].wrappedValue

        var replacement: CanvasTool = {
            switch eraserType {
                case .pixel: return Constants.pixelEraserDefault
                case .vector: return Constants.vectorEraserDefault
            }
        }()

        // Keep the same tool 'kind' (dropdown vs inline) to avoid changing UI behavior
        replacement.type = existingTool.type

        // Preserve identity and selection if present so the activation / selected size doesn't get lost
        replacement.id = existingTool.id
        replacement.isSelectable = existingTool.isSelectable
        replacement.indexSizeSelectedValue = existingTool.indexSizeSelectedValue
        // If existing tool was active, keep it active after the swap
        if existingTool.isActive {
            // ensure replacement becomes active
            if !replacement.isActive {
                replacement.toogleIsActive()
            }
        }

        // Preserve custom sizes (users may have changed widths via the size selector)
        if !existingTool.sizes.isEmpty {
            replacement.sizes = existingTool.sizes
        }

        // Ensure replacement's internal PK tool width matches the preserved selected size
        replacement.updateSelectedSizeValue(replacement.indexSizeSelectedValue)

        tools[indexToUpdate].wrappedValue = replacement
    }

    // MARK: - Private functions
    private func updateViewData(_ settings: SettingsData?) {
        guard let settings = settings else { return }

        settingsTitle = settings.name
        pageLines = settings.pageLines
        loadedDate = settings.creationDate
        notesSettingsModeN = settings.modeN
        notesSettingsModeR = settings.modeR
        //notesSettingsModeP = settings.modeP!
        distanceUnits = settings.distanceUnitType

        isLoadingSettings = false
    }

    private func updateScrollModeNSettings() {
        switch notesSettingsModeN.scrollType {
            case .fullPage:
                if notesSettingsModeN.orientation != .portrait {
                    notesSettingsModeN.scrollType = .roll
                }

            case .roll:
                if notesSettingsModeN.orientation != .landscape {
                    notesSettingsModeN.scrollType = .fullPage
                }
        }
    }
    
    private func updateScrollModeRSettings() {
        switch notesSettingsModeR.scrollType {
            case .fullPage:
                if notesSettingsModeR.orientation != .portrait {
                    notesSettingsModeR.scrollType = .roll
                }

            default: break
        }
    }
    
    private func updateAvailableReadingLines() {
        switch notesModeSelected {
            case .R:
                isReadingLineSettingsAvailable = pageLines > 1 && notesSettingsModeR.scrollType == .roll

                if isReadingLineSettingsAvailable &&
                    notesSettingsModeR.pageSettings.isReadingLineActive &&
                    pageLines > 1 {

                    readingLineValues = []

                    for index in 1...pageLines {
                        readingLineValues.append(.init(title: "\(index)",
                                                       data: index))
                    }

                    if let selectedLine = readingLineValues.first?.data,
                       !(1...pageLines).contains(notesSettingsModeR.pageSettings.readingLine) {
                        notesSettingsModeR.pageSettings.readingLine = selectedLine
                    }
                } else {
                    notesSettingsModeR.pageSettings.isReadingLineActive = false
                    notesSettingsModeR.pageSettings.readingLine = -1
                }

            case .N, .P:
                isReadingLineSettingsAvailable = false
                notesSettingsModeN.pageSettings.isReadingLineActive = false
                notesSettingsModeN.pageSettings.readingLine = -1
        }
    }
    
    private func isEnabledFullPage() -> Bool {
        switch notesModeSelected {
            case .N: return notesSettingsModeN.orientation == .portrait
            case .R: return notesSettingsModeR.orientation == .portrait
            case .P: return notesSettingsModeP.orientation == .portrait
        }
    }
    
    private func isEnabledRoll() -> Bool {
        switch notesModeSelected {
            case .N: return (notesSettingsModeN.orientation == .landscape || !isDocumentWithImages())
            case .R: return true
            case .P: return false
        }
    }

    private func loadDefaultSettings() async -> SettingsData? {
        await getSettingsDocument.getDefaultSettings()
    }

    private func showMessage(_ data: MessageBannerView.BannerData) {
        messageBannerData = data
        showMessageBanner = true
    }

    private func saveDocumentSettings() {
        var documentToSaved = document

        documentToSaved?.settingsData = SettingsData(
            id: document?.settingsData?.id ?? .init(),
            creationDate: document?.settingsData?.creationDate ?? .now,
            modificationDate: .now,
            version: Versions.settings,
            name: settingsTitle,
            pageLines: pageLines,
            modeN: notesSettingsModeN,
            modeR: notesSettingsModeR,
            modeP: notesSettingsModeP,
            distanceUnitType: self.distanceUnits
        )

        Task { [weak self] in
            guard let document = documentToSaved else {
                self?.showMessage(.init(title: .msgSettingsSaveTitle,
                                        detail: .msgSettingsSaveErrorFields,
                                        type: .error))
                return
            }


            let result = await self?.saveDocumentUseCase.save(for: document)
            switch result {
                case .success(let savedDocument):
                    self?.document = savedDocument
                    // Notify other parts of the app (e.g. NotesState) that settings were saved
                    NotificationCenter.default.post(name: Notification.notificationSettingsSaved, object: savedDocument)
                    self?.showMessage(.init(title: .msgSettingsSaveTitle,
                                            detail: .msgSettingsSaveSuccess,
                                            type: .success))

                default:
                    self?.showMessage(.init(title: .msgSettingsSaveTitle,
                                            detail: .msgSettingsSaveErrorFields,
                                            type: .error))
            }
        }
    }

    private func saveTemplateSettings() {
        if let settingsNameValidationError = settingsNameValidation() {
            settingsNameError = settingsNameValidationError
            showMessage(.init(title: .msgSettingsSaveTitle,
                              detail: .msgSettingsSaveErrorName,
                              type: .error))
        } else {
            settingsNameError = nil
            let settingsTemplateData = SettingsData(
                id: settingsTemplate?.id ?? .init(),
                creationDate: settingsTemplate?.creationDate ?? .now,
                modificationDate: .now,
                version: Versions.settings,
                name: settingsTitle,
                pageLines: pageLines,
                modeN: notesSettingsModeN,
                modeR: notesSettingsModeR,
                modeP: notesSettingsModeP,
                filename: settingsTemplate?.filename,
                fileUrl: settingsTemplate?.fileUrl,
                distanceUnitType: distanceUnits)

            Task { [weak self] in
                let result = await self?.saveSettingsUseCase.save(for: settingsTemplateData)

                switch result {
                    case .success(let savedSettingsTemplate):
                        self?.settingsTemplate = savedSettingsTemplate
                        self?.showMessage(.init(title: .msgSettingsSaveTitle,
                                                detail: .msgSettingsSaveSuccess,
                                                type: .success))

                    case .failure(let error):
                        switch error {
                            case .archiveAlreadyExists:
                                self?.showMessage(.init(title: .msgSettingsSaveTitle,
                                                        detail: .msgFoldersArchiveDuplicate,
                                                        type: .error))

                            default:
                                self?.showMessage(.init(title: .msgSettingsSaveTitle,
                                                        detail: .msgSettingsSaveErrorFields,
                                                        type: .error))
                        }

                    case .none:
                        break
                }
            }
        }
    }
    
    private func createTemplateSettings() {
        if let settingsNameValidationError = settingsTemplateNameValidation() {
            settingsNameError = settingsNameValidationError
            showMessage(.init(title: .msgSettingsSaveTitle,
                              detail: .msgSettingsSaveErrorName,
                              type: .error))
        } else {
            settingsNameError = nil
            let settingsTemplateData = SettingsData(
                id: settingsTemplate?.id ?? .init(),
                creationDate: settingsTemplate?.creationDate ?? .now,
                modificationDate: .now,
                version: Versions.settings,
                name: settingsTemplateTitle,
                pageLines: pageLines,
                modeN: notesSettingsModeN,
                modeR: notesSettingsModeR,
                modeP: notesSettingsModeP,
                filename: settingsTemplate?.filename,
                fileUrl: settingsTemplate?.fileUrl,
                distanceUnitType: distanceUnits)

            Task { [weak self] in
                let result = await self?.saveSettingsUseCase.save(for: settingsTemplateData)

                switch result {
                    case .success(let savedSettingsTemplate):
                        self?.showMessage(.init(title: .msgSettingsSaveTitle,
                                                detail: .msgSettingsSaveSuccess,
                                                type: .success))

                    case .failure(let error):
                        switch error {
                            case .archiveAlreadyExists:
                                self?.showMessage(.init(title: .msgSettingsSaveTitle,
                                                        detail: .msgFoldersArchiveDuplicate,
                                                        type: .error))

                            default:
                                self?.showMessage(.init(title: .msgSettingsSaveTitle,
                                                        detail: .msgSettingsSaveErrorFields,
                                                        type: .error))
                        }

                    case .none:
                        break
                }
            }
        }
    }

    private func settingsNameValidation() -> String? {
        if settingsTitle.isNotEmpty && settingsTitle.validate(with: String.regexTextString) {
            return nil
        } else {
            return .fieldErrorInvalidFormat
        }
    }

    private func settingsTemplateNameValidation() -> String? {
        if settingsTemplateTitle.isNotEmpty && settingsTemplateTitle.validate(with: String.regexTextString) {
            return nil
        } else {
            return .fieldErrorInvalidFormat
        }
    }
    
    private func setObservers() {
        Publishers.MergeMany(
            $settingsTitle
        )
        .compactMap { [weak self] _ in
            if !(self?.isLoadingSettings ?? false) {
                return self?.isSettingsTitleValid ?? false
            } else {
                return nil
            }
        }
        .assign(to: \.isSaveSettingsEnable,
                on: self)
        .store(in: &cancellables)
    }
}
