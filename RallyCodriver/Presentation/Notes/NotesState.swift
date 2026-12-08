// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit
import Combine

protocol NotesStateDelegate: AnyObject {
    func update(notesMode: NoteModeType)
    func update(split: SplitTimeConfiguration) -> SplitTimeConfiguration
    func updateDocumentSettings()
    func addSplitTime(_ splitTime: SplitTime?, to split: SplitTimeConfiguration)
    func addFinishSplitTime(_ split: SplitTime?)
    func noteDataUpdated() -> NoteData
    func restoreSplitActions()
    func activateSplitTimeMode()
    var isSplitTimeModeActive: Bool { get }
    func clearDelegate()
}

protocol NotesLocationDelegate: AnyObject {
    func updateTotalTripMessage(_ distance: Double)
    func updatePartialTripMessage(_ distance: Double)
}

@MainActor
class NotesState: ObservableObject {
    // MARK: Injected properties
    @Injected private var locationProvider: LocationProviderProtocol
    @Injected private var getDocumentUseCase: GetDocumentDataUseCaseProtocol
    @Injected private var getCanvasToolsUseCase: GetCanvasToolsUseCaseProtocol
    @Injected private var saveDocumentUseCase: SaveDocumentUseCaseProtocol
    @Injected private var saveNoteUseCase: SaveNoteDataUseCaseProtocol

    // MARK: Published properties
    @Published var showLoading: Bool = false
    @Published var showToolsSelector: Bool = false
    @Published var showManagePages: Bool = false
    @Published var showMagicButtons: Bool = false
    @Published var showMessageBanner: Bool = false
    @Published var showAddAnimation: Bool = false
    @Published var showBackConfirmation: Bool = false
    @Published var changeToModeN: Bool = false
    @Published var notesMode: NoteModeType = .N
    @Published var canvasTools: [any ToolbarItem] = []
    @Published var toolbarActions: [ToolbarAction] = []
    @Published var magicButtons: [CanvasTool?] = []
    @Published var currentTimedSplit: SplitTimeViewData?
    @Published var finishStageSplit: SplitTimeViewData?
    @Published var stageRunSelectedDistance: String = ""
    @Published var isUndoEnabled: Bool = false
    @Published var isRedoEnabled: Bool = false
    @Published var showSubscription: Bool = false
    
#if RC_SUSCRIPTIONS
    @Published var validSubscription: Bool = false /// SubscriptionsView
#else
    @Published var validSubscription: Bool = true /// SubscriptionsView
#endif
    
    // MARK: Headers State
    weak var delegate: NotesStateDelegate?
    var headerNState: HeaderNotesNState
    var headerRState: HeaderNotesRState
    var headerPState: HeaderNotesNState
    var messageBannerData: MessageBannerView.BannerData?
    var stageRunSelected: StageRunData
    var distanceUnitType: DistanceUnitType

    var notesSettings: NoteSettings? {
        switch notesMode {
            case .N:
                return document.settingsData?.modeN
            case .R:
                return document.settingsData?.modeR
            case .P:
                return document.settingsData?.modeP
        }
    }

    var stageNum: String {
        switch notesMode {
            case .N:
                return document.stageData.coverData?.stageRuns.compactMap {
                    $0.num
                }.joined(separator: "/") ?? ""

            case .R:
                if let num = stageRunSelected.num, num.isNotEmpty {
                    return num
                } else {
                    return ""
                }
            case .P:
                return ""
        }
    }
    
    var settingsOrientation: SimpleOrientation {
        switch notesMode {
            case .N:
                return document.settingsData?.modeN.orientation ?? .portrait
            case .R:
                return document.settingsData?.modeR.orientation ?? .portrait
            case .P:
                return document.settingsData?.modeP.orientation ?? .portrait
        }
    }

    // MARK: Private properties
    private var canvasState: CanvasState?
    private var navigationRouter: NavigationRouter?
    private var cancellablesTools = Set<AnyCancellable>()
    private var cancellables = Set<AnyCancellable>()
    private var cancellablesLocationProvider = Set<AnyCancellable>()
    private(set) var document: DocumentData
    private var lastDeviceOrientation: UIDeviceOrientation
    private var totalStagesCount: Int
    private var splitsToCompare: SplitsToCompare?
    private var splitsTimingDate: Date?
    private var isBack: Bool = false
    private var undoManager: UndoManager?
    private var isUndoRedoStateChanged = false
    private var isUndoRedoStateInit = false
    private var observers: [NSObjectProtocol] = []

    private var notesLocationDelegate: NotesLocationDelegate {
        switch notesMode {
            case .N: return headerNState
            case .R: return headerRState
            case .P: return headerPState
        }
    }

    private var magicButtonsForMode: [CanvasTool?] {
        notesSettings?.magicButtonsSettings ?? []
    }

    private var finishStageSplitToCompare: SplitTime? {
        guard let splitsToCompare else { return nil }
        return .init(time: splitsToCompare.finishTime)
    }

    
    // MARK: - Initializers
    init(document: DocumentData,
         stageRunSelected: StageRunData,
         splitsToCompare: SplitsToCompare? = nil)
    {
        self.document = document
        self.stageRunSelected = stageRunSelected
        self.totalStagesCount = document.stageData.coverData?.stageRuns.count ?? 1
        self.splitsToCompare = splitsToCompare
        self.distanceUnitType = document.settingsData?.distanceUnitType ?? .km
        self.stageRunSelectedDistance = stageRunSelected.distance.formattedDistance(distanceUnitType.rawValue)
        self.lastDeviceOrientation = document.settingsData?.modeN.orientation.deviceOrientation ?? .unknown

        headerNState = HeaderNotesNState()
        headerPState = HeaderNotesNState()
        headerRState = HeaderNotesRState(stageDistance: stageRunSelected.distance,
                                         //stageStartTime: stageRunSelected.time?.toFormattedShortTime)
                                         stageStartTime: stageRunSelected.time?.toFormattedTime)

        headerNState.delegate = self
        headerPState.delegate = self
        headerRState.delegate = self

        setLocationObservers()
        setToolsObservers()

        if locationProvider.isGPSAuthorizated && !locationProvider.isGPSActive {
            locationProvider.startUpdatingLocation()
        }

        undoManagerObservers()
    }

    // settings saved observer removed to avoid cross-actor closure issues.

    deinit {
        observers.forEach {
            NotificationCenter.default.removeObserver($0)
        }
        observers.removeAll()
    }

    // MARK: - Public functions
    func onNotesAppear(
        router: NavigationRouter?,
        mainWindowSize: CGSize,
        undoManager: UndoManager?,
        canvasState: CanvasState
    ) {
        navigationRouter = router
        self.undoManager = undoManager
        self.canvasState = canvasState
        updateDocumentData()
    }

    func onNotesDissapear() {
        Task { [weak self] in
            if self?.isBack == false {
                await self?.saveDataAndUpdate()
            }
        }
    }
    
    func onOrientationChanged(_ newOrientation: UIDeviceOrientation) {
        if lastDeviceOrientation == .unknown || (lastDeviceOrientation.simpleOrientation != newOrientation.simpleOrientation) {
            lastDeviceOrientation = newOrientation
        }
    }

    func onBackPressed() {
        showBackConfirmation = true
    }

    func onConfirmBack() {
        showBackConfirmation = false
        showLoading = true

        observers.forEach {
            NotificationCenter.default.removeObserver($0)
        }
        observers.removeAll()
        
        Task { [weak self] in
            await self?.saveData()
            self?.isBack = true
            self?.showLoading = false
            self?.navigationRouter?.back()
        }
    }
    
    // MARK: - Undo Manager -
    private func undoManagerObservers() {
        let undoCheckpointObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NSUndoManagerCheckpoint,
            object: nil,
            queue: nil) { notification in
                DispatchQueue.main.async { [weak self] in
                    self?.updateUndoCheckPoint()
                }
            }
        observers.append(undoCheckpointObserver)

        let undoChangeObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NSUndoManagerWillUndoChange,
            object: nil,
            queue: nil) { notification in
                DispatchQueue.main.async { [weak self] in
                    self?.updateUndoState()
                }
            }
        observers.append(undoChangeObserver)

        let redoChangeObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NSUndoManagerWillRedoChange,
            object: nil,
            queue: nil) { notification in
                DispatchQueue.main.async { [weak self] in
                    self?.updateRedoState()
                }
            }
        observers.append(redoChangeObserver)
        
        let closeUndoGroupChangeObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NSUndoManagerDidCloseUndoGroup,
            object: nil,
            queue: nil) { notification in
                DispatchQueue.main.async { [weak self] in
                    self?.closeUndoGroupChange()
                }
            }
        observers.append(closeUndoGroupChangeObserver)

        //updateRedoState()
    }

    private func updateUndoCheckPoint() {
        if !isUndoRedoStateChanged || !isUndoRedoStateInit {
            isUndoRedoStateInit = true
            isUndoRedoStateChanged = true
            
            let canUndo = undoManager?.canUndo ?? false
            let canRedo = undoManager?.canRedo ?? false
            
            if (isUndoEnabled != canUndo) ||
                (isRedoEnabled != canRedo) {
                
                isUndoEnabled = canUndo
                isRedoEnabled = canRedo
                
                print("- UNDO", isUndoEnabled)
                print("- REDO", isRedoEnabled)
            }
            
            print("**")
        }
    }

    private func updateUndoState() {
        isUndoRedoStateChanged = false;
        isUndoEnabled = undoManager?.canUndo ?? false
        
        print("* UNDO", isUndoEnabled)
        
        updateRedoState()
    }

    private func updateRedoState() {
        isUndoRedoStateChanged = false;
        isRedoEnabled = undoManager?.canRedo ?? false
        
        print("* REDO", isRedoEnabled)
    }
    
    private func closeUndoGroupChange() {
        isUndoRedoStateInit = false
        isRedoEnabled = undoManager?.canRedo ?? false
        
        print("* CLOSE")
    }

    // MARK: - Notes Mode -
    private func updateNotesMode(_ mode: NoteModeType) {
        guard notesMode != mode else { return }
        Task { [weak self] in
            await self?.saveDataAndUpdate()

            self?.notesMode = mode
            self?.deactivateButtons()

            // Ensure the Magic button is enabled by default when switching modes
            self?.activateMagicButtonsByDefault()

            self?.getCanvasToolsUseCase.fetch(
                for: mode,
                from: self?.document.settingsData
            )

            self?.delegate?.update(notesMode: mode)

            // Update GPS status
            if let locationProvider = self?.locationProvider {
                self?.updateTool(type: .gps,
                                 isActive: (locationProvider.isGPSAuthorizated && locationProvider.isGPSActive))
                if (!locationProvider.isGPSAuthorizated || !locationProvider.isGPSActive) {
                    self?.notesLocationDelegate.updateTotalTripMessage(0)
                    self?.notesLocationDelegate.updatePartialTripMessage(0)
                }
            }

            // Update magicButtons button data
            self?.onMagicButtonPressed(show: self?.notesSettings?.isActiveMagicButtons ?? false)
        }
    }

    func onStartTimeUpdate(_ hours: Int, _ minutes: Int, _ seconds: Int) {
        let startTime = StartTime(hours: hours, minutes: minutes, seconds: seconds)
        stageRunSelected.time = startTime
        headerRState.stageStartTime = startTime.toFormattedTime

        Task { [weak self] in
            let stageRun = self?.document.stageData.coverData?.stageRuns.compactMap {
                if $0 == self?.stageRunSelected {
                    return StageRunData(id: $0.id,
                                        num: $0.num,
                                        time: startTime,
                                        name: $0.name,
                                        needLights: $0.needLights,
                                        distance: $0.distance)
                } else {
                    return $0
                }
            }

            guard let stageRun else { return }

            self?.document.stageData.coverData?.stageRuns = stageRun
            await self?.saveDataAndUpdate()
        }
    }

    func onToolbarItemPressed(_ tool: any ToolbarItem, currentTool: CanvasTool?) {
        // Deactivate timeSplit when any other action is pressed
        if let toolbarAction = tool as? ToolbarAction, toolbarAction.type != .timeSplit {
            if delegate?.isSplitTimeModeActive == true {
                delegate?.restoreSplitActions()
                updateTool(type: .timeSplit, isActive: false)
            }
        } else if tool is CanvasTool {
            if delegate?.isSplitTimeModeActive == true {
                delegate?.restoreSplitActions()
                updateTool(type: .timeSplit, isActive: false)
            }
        }

        switch tool {
            case let toolbarAction as ToolbarAction:
                switch toolbarAction.type {
                    case .gps:
                        if locationProvider.isGPSAuthorizated == true {
                            getCanvasToolsUseCase.manageActionPressed(tool,
                                                                      currentTool: currentTool)
                            onGPSPressed(isActive: !toolbarAction.isActive)
                        } else {
                            sendMessage(.init(title: .msgGpsAuthorization,
                                              detail: .msgGpsLocalization,
                                              type: .warning))
                        }
                        
                    case .magicButtons:
                        if magicButtons.isNotEmpty {
                            getCanvasToolsUseCase.manageActionPressed(tool,
                                                                      currentTool: currentTool)
                            onMagicButtonPressed(show: !toolbarAction.isActive)
                        } else {
                            sendMessage(.init(title: .magicButtonsConfiguration,
                                              detail: .msgMagicButtonsEmpty,
                                              type: .warning))
                        }
                        
                    case .settings:
                        onSettingsPressed()
                        
                    case .timeSplit:
                        delegate?.activateSplitTimeMode()
                        updateTool(type: .timeSplit, isActive: delegate?.isSplitTimeModeActive ?? false)
                        
                    case .managePages:
                        onManagePagesPressed()
                        
                    case .toolsSelector:
                        getCanvasToolsUseCase.manageActionPressed(tool,
                                                                  currentTool: currentTool)
                        onShowToolsSelectorPressed(show: !toolbarAction.isActive)

                    case .undo:
                        undoManager?.undo()

                    case .redo:
                        undoManager?.redo()
                }
                
            default:
                // When a canvas tool is selected, deactivate any active selectable toolbar actions
                // This ensures mutual exclusivity between canvas tools and toolbar actions like magic button
                deactivateSelectableToolbarActions()
                getCanvasToolsUseCase.manageActionPressed(tool,
                                                          currentTool: currentTool)
        }
    }
    
    func showMessageBanner(_ show: Bool) {
        showMessageBanner = show
        
        if !showMessageBanner {
            messageBannerData = nil
        }
    }
    
    func sendMessage(_ bannerData: MessageBannerView.BannerData) {
        messageBannerData = bannerData
        showMessageBanner = true
        
        DispatchQueue.main.asyncAfter(deadline: bannerData.type.timeToShow) {
            withAnimation {
                self.showMessageBanner = false
            }
        }
    }

    func onSplitTapped(_ split: SplitTimeConfiguration) {
        if headerRState.chronometerState == .started, let splitsTimingDate {
            // Get form header chronometerTimedInterval and update split time
            let chronometerTimedInterval = headerRState.chronometerTimedInterval

            let splitTime = SplitTime(
                timedDate: splitsTimingDate,
                time: chronometerTimedInterval <= 0 ? nil : chronometerTimedInterval
            )

            // Update split time in list of splits and document data
            delegate?.addSplitTime(splitTime, to: split)

            // Update header split time
            currentTimedSplit = .init(
                splitNumber: split.number,
                splitTime: splitTime,
                targetSplitTime: splitToCompare(for: split.number)
            )

            Task { [weak self] in
                await self?.saveDataAndUpdate()
            }
        }
    }
    
    // MARK: - Private functions
    private func setToolsObservers() {
        getCanvasToolsUseCase.canvasToolItems
            .receive(on: DispatchQueue.main)
            .sink { [weak self] canvasToolItems in
                self?.canvasTools = canvasToolItems

                let canvasTools = canvasToolItems.filter { $0 is CanvasTool }
                if canvasTools.isNotEmpty {
                    switch self?.notesMode ?? .N {
                        case .N: self?.document.settingsData?.modeN.toolsSettings = canvasTools
                        case .R: self?.document.settingsData?.modeR.toolsSettings = canvasTools
                        case .P: self?.document.settingsData?.modeP.toolsSettings = canvasTools
                    }
                }
            }
            .store(in: &cancellables)
        
        getCanvasToolsUseCase.toolbarItems
            .receive(on: DispatchQueue.main)
            .sink { [weak self] toolbarItems in
                self?.toolbarActions = toolbarItems

                // Update gps button data
                self?.updateTool(type: .gps,
                                 isActive: ((self?.locationProvider.isGPSAuthorizated ?? false) && (self?.locationProvider.isGPSActive ?? false)))

                // Update magicButtons button data
                self?.updateTool(type: .magicButtons,
                                 isActive: self?.notesSettings?.isActiveMagicButtons ?? false)
            }
            .store(in: &cancellables)
    }
    
    private func showAddPageAnimation() {
        showAddAnimation = true
        DispatchQueue.main.asyncAfter(deadline: .now() + Constants.addAnimationDuration) { [weak self] in
            self?.showAddAnimation = false
        }
    }

    private func deactivateButtons() {
        updateTool(type: .toolsSelector, isActive: false)
    }

    private func setLocationObservers() {
        locationProvider.totalDistancePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] totalDistanceMoved in
                guard let self else { return }
                self.notesLocationDelegate.updateTotalTripMessage(totalDistanceMoved)
            }
            .store(in: &cancellablesLocationProvider)

        locationProvider.partialDistancePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] partialDistanceMoved in
                guard let self else { return }
                self.notesLocationDelegate.updatePartialTripMessage(partialDistanceMoved)
            }
            .store(in: &cancellablesLocationProvider)
    }

    private func updateDocumentData() {
        Task { [weak self] in
            guard let documentUrl = self?.document.fileUrl else { return }
            if let updatedDocument = await self?.getDocumentUseCase.document(for: documentUrl) {
                self?.document = updatedDocument
            }

            self?.lastDeviceOrientation = self?.settingsOrientation.deviceOrientation ?? .portrait
            self?.locationProvider.measurementSystem = self?.document.settingsData?.distanceUnitType ?? .km

            // Ensure the Magic button is enabled by default every time the user enters the canvas
            self?.activateMagicButtonsByDefault()

            if let notesMode = self?.notesMode {
                self?.getCanvasToolsUseCase.fetch(
                    for: notesMode,
                    from: self?.document.settingsData
                )
            }

            if let magicButtonsForMode = self?.magicButtonsForMode {
                self?.magicButtons = magicButtonsForMode
            }

            self?.delegate?.updateDocumentSettings()
        }
    }

    /// Forces the Magic button to be active for the current mode when entering the canvas.
    /// This ensures the vertical selection bar is always visible on first entry,
    /// regardless of any previously saved deactivated state.
    private func activateMagicButtonsByDefault() {
        switch notesMode {
            case .N: document.settingsData?.modeN.isActiveMagicButtons = true
            case .R: document.settingsData?.modeR.isActiveMagicButtons = true
            case .P: document.settingsData?.modeP.isActiveMagicButtons = true
        }
    }

    private func splitToCompare(for number: Int) -> SplitTime? {
        guard let splitsToCompare,
              let splitTime = splitsToCompare.splits.first(where: { $0.number == number })?.time else { return nil }
        return .init(time: splitTime)
    }
}

// MARK: - HeaderNotesDelegate extension
extension NotesState: HeaderNotesDelegate {
    var isGPSAuthorizated: Bool {
        locationProvider.isGPSAuthorizated
    }

    var isGPSActive: Bool {
        locationProvider.isGPSActive
    }

    func resetTotalDistanceLocation() {
        locationProvider.resetTotalDistanceLocation()
    }

    func resetPartialDistanceLocation() {
        locationProvider.resetPartialDistanceLocation()
    }

    func manageToolAction(_ tool: any ToolbarItem, currentTool: CanvasTool?) {
        onToolbarItemPressed(tool, currentTool: currentTool)
        
        switch notesMode {
            case .N: headerNState.updateToolbarItemPressed(tool)
            case .R: headerRState.updateToolbarItemPressed(tool)
            case .P: headerPState.updateToolbarItemPressed(tool)
        }
    }

    func updateTool(type: ToolbarActionType, isActive: Bool) {
        if let toolbarAction = getCanvasToolsUseCase.updateTool(type: type, isActive: isActive) {
            switch toolbarAction.type {
                case .gps:
                    onGPSPressed(isActive: toolbarAction.isActive)
                    
                case .magicButtons:
                    onMagicButtonPressed(show: toolbarAction.isActive)
                    
                case .settings:
                    onSettingsPressed()
                    
                case .managePages:
                    onManagePagesPressed()
                    
                case .toolsSelector:
                    onShowToolsSelectorPressed(show: toolbarAction.isActive)
                
                default: break
            }
        }
    }
    
    func onShowToolsSelectorPressed(show: Bool) {
        showToolsSelector = show
    }
    
    func onChangeModePressed(_ mode: NoteModeType) {
        switch mode {
            case .N: updateNotesMode(.R)
            case .R: updateNotesMode(.N)
            case .P: updateNotesMode(.P)
        }
    }
    
    func onMagicButtonPressed(show: Bool) {
        if show {
            magicButtons = magicButtonsForMode
        }

        switch notesMode {
            case .N: document.settingsData?.modeN.isActiveMagicButtons = show
            case .R: document.settingsData?.modeR.isActiveMagicButtons = show
            case .P: document.settingsData?.modeP.isActiveMagicButtons = show
        }

        showMagicButtons = show
    }
    
    func onGPSPressed(isActive: Bool) {
        if isActive {
            if locationProvider.isGPSAuthorizated {
                locationProvider.startUpdatingLocation()
                messageBannerData = .init(title: .gpsActivate,
                                          detail: .msgGpsLocalization,
                                          type: .success)
                showMessageBanner = true
            } else {
                messageBannerData = .init(title: .gpsNotAuthorizated,
                                          detail: .msgGpsAuthorization,
                                          type: .error)
                showMessageBanner = true
            }
        } else {
            if locationProvider.isGPSAuthorizated {
                locationProvider.stopUpdatingLocation()
                messageBannerData = .init(title: .gpsDisabled,
                                          detail: .msgGpsLocalizationStopped,
                                          type: .success)
                showMessageBanner = true
            }
        }
        
        if (showMessageBanner) {
            DispatchQueue.main.asyncAfter(deadline: messageBannerData!.type.timeToShow) {
                withAnimation {
                    self.showMessageBanner = false
                }
            }
        }
    }
    
    func onManagePagesPressed() {
        if !validSubscription {
            showSubscription.toggle()
            return
        }
        
        let mode: NoteModeType = .P
        guard notesMode != mode else { return }
        Task { [weak self] in
            await self?.saveDataAndUpdate()

            self?.notesMode = mode
            self?.deactivateButtons()

            // Ensure the Magic button is enabled by default when switching to Pages mode
            self?.activateMagicButtonsByDefault()

            self?.getCanvasToolsUseCase.fetch(
                for: mode,
                from: self?.document.settingsData
            )

            self?.delegate?.update(notesMode: mode)

            // Update GPS status
            if let locationProvider = self?.locationProvider {
                self?.updateTool(type: .gps,
                                 isActive: (locationProvider.isGPSAuthorizated && locationProvider.isGPSActive))
                if (!locationProvider.isGPSAuthorizated || !locationProvider.isGPSActive) {
                    self?.notesLocationDelegate.updateTotalTripMessage(0)
                    self?.notesLocationDelegate.updatePartialTripMessage(0)
                }
            }

            // Update magicButtons button data
            self?.onMagicButtonPressed(show: self?.notesSettings?.isActiveMagicButtons ?? false)
            
            self?.delegate?.restoreSplitActions()
            self?.updateTool(type: .timeSplit, isActive: false)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self?.showManagePages = true
            }
        }
    }
    
    func onSettingsPressed() {
        Task { [weak self] in
            await self?.saveDataAndUpdate()
            
            // Mark the currently active canvas tool in the document settings
            // so it's preserved when user returns from settings
            self?.markActiveToolInSettings()

            if let document = self?.document {
                self?.delegate?.restoreSplitActions()
                self?.updateTool(type: .timeSplit, isActive: false)
                self?.navigationRouter?.push(
                    to: .settings,
                    with: [.document: document]
                )
            }
        }
    }
    
    /// Marks the currently active canvas tool in the document settings before navigating to settings.
    /// This ensures that when user returns from settings, the same tool is still active
    private func markActiveToolInSettings() {
        guard let canvasState = canvasState, let settingsData = document.settingsData else { return }
        let currentToolId = canvasState.currentTool.id
        
        switch notesMode {
            case .N:
                updateModeToolsActiveState(currentToolId: currentToolId, modeSettings: &document.settingsData!.modeN)
            case .R:
                updateModeToolsActiveState(currentToolId: currentToolId, modeSettings: &document.settingsData!.modeR)
            case .P:
                updateModeToolsActiveState(currentToolId: currentToolId, modeSettings: &document.settingsData!.modeP)
        }
    }
    
    /// Helper to update the active state of tools in a given mode
    private func updateModeToolsActiveState(currentToolId: String, modeSettings: inout NoteSettings) {
        for index in 0..<modeSettings.toolsSettings.count {
            if var canvasTool = modeSettings.toolsSettings[index] as? CanvasTool {
                // Deactivate all tools first
                if canvasTool.isActive {
                    canvasTool.toogleIsActive()
                }
                modeSettings.toolsSettings[index] = canvasTool
            }
        }
        
        // Now activate only the tool matching the current tool ID
        for index in 0..<modeSettings.toolsSettings.count {
            if var canvasTool = modeSettings.toolsSettings[index] as? CanvasTool {
                if canvasTool.id == currentToolId && !canvasTool.isActive {
                    canvasTool.toogleIsActive()
                    modeSettings.toolsSettings[index] = canvasTool
                    break
                }
            }
        }
    }

    func onChronometerStateChanged(_ state: ChronometerState, _ time: TimeInterval?) {
        switch state {
            case .initial:
                // RESET SPLITS DATA FOR NEW SPLITS
                splitsTimingDate = nil
                finishStageSplit?.splitTime = nil
                currentTimedSplit?.splitTime = nil

            case .started:
                splitsTimingDate = Date()

            case .stopped:
                guard let time, let splitsTimingDate else { return }

                if let finishStageSplit, finishStageSplit.splitTime != nil {
                    self.finishStageSplit?.splitTime = .init(
                        timedDate: splitsTimingDate,
                        time: time
                    )
                } else {
                    finishStageSplit = .init(
                        splitTime: .init(
                            timedDate: splitsTimingDate,
                            time: time
                        ),
                        targetSplitTime: finishStageSplitToCompare
                    )
                }

                delegate?.addFinishSplitTime(finishStageSplit?.splitTime)

                Task { [weak self] in
                    await self?.saveDataAndUpdate()
                }
        }
    }

    @discardableResult
    private func saveDataAndUpdate() async -> DocumentData? {
        if let noteData = delegate?.noteDataUpdated() {
            await saveDataAndUpdate(with: noteData)
        } else {
            document
        }
    }

    private func saveData() async {
        if let noteData = delegate?.noteDataUpdated() {
            await saveData(with: noteData)
        }
    }
}

// MARK: - CanvasStateDelegate extension
extension NotesState: CanvasStateDelegate {
    func dispatchShowAddAnimation() {
        showAddPageAnimation()
    }

    func dispatchShowLoading(_ show: Bool) {
        showLoading = show
    }

    @discardableResult
    func saveDataAndUpdate(with notesData: NoteData) async -> DocumentData? {
        let updatedDocument = await saveNoteUseCase.save(for: notesData,
                                                         to: document)

        if let updatedDocument {
            self.document = updatedDocument
        }

        return updatedDocument
    }

    func saveData(with notesData: NoteData) async {
        await saveNoteUseCase.save(for: notesData,
                                   to: document)
    }

    func restoreUndoManager() {
        self.undoManager?.removeAllActions()
        self.isRedoEnabled = false
        self.isUndoEnabled = false
        self.isUndoRedoStateChanged = false
        self.isUndoRedoStateInit = false
    }
    
    // MARK: - Helper Methods
    
    /// Deactivates all active selectable toolbar actions (excluding GPS and magicButtons which are independent)
    /// Called when a canvas tool is selected to ensure mutual exclusivity
    /// GPS button operates independently and should only be toggled when explicitly clicked
    /// magicButtons operates as an independent toggle and coexists with drawing tools
    private func deactivateSelectableToolbarActions() {
        // Magic button is excluded from auto-deactivation - it operates as an independent toggle
        // GPS button is excluded from auto-deactivation and operates independently
        
        // Deactivate tools selector if active
        if let toolsSelectorIndex = toolbarActions.firstIndex(where: { $0.type == .toolsSelector && $0.isActive }) {
            var toolsSelector = toolbarActions[toolsSelectorIndex]
            toolsSelector.toogleIsActive()
            toolbarActions[toolsSelectorIndex] = toolsSelector
            onShowToolsSelectorPressed(show: false)
        }
    }
}
