// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import Combine
import SwiftUI
import PencilKit

@MainActor
class DocumentState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var saveDocumentUseCase: SaveDocumentUseCaseProtocol
    @Injected private var getDocumentDataUseCase: GetDocumentDataUseCaseProtocol
    @Injected private var exportNoteUseCase: ExportNoteUseCaseProtocol
    @Injected private var getStageInfoDefaultsUseCase: GetStageInfoDefaultsUseCaseProtocol
    @Injected private var renameArchiveUseCase: RenameArchiveUseCaseProtocol

    // MARK: - Published properties
    @Published var showMessageBanner: Bool = false
    @Published var showPopup: Bool = false
    @Published var showOK: Bool = false
    @Published var showSOS: Bool = false
    @Published var isDocumentCreated = false
    @Published var year: String = ""
    @Published var yearError: String?
    @Published var championship: String = ""
    @Published var championshipError: String?
    @Published var rally: String = ""
    @Published var rallyError: String?
    @Published var stageName: String = ""
    @Published var stageNameError: String?
    @Published var distance: String = ""
    @Published var distanceError: String?
    @Published var driverName: String = ""
    @Published var driverNameError: String?
    @Published var carName: String = ""
    @Published var carNameError: String?
    @Published var stageTypeSelected: StageType?
    @Published var isStartNotesAvailable = true
    @Published var showLoadingExport: Bool = false
    
    // MARK: - Public properties
    var messageBannerData: MessageBannerView.BannerData?
    var coverState: CoverState
    var stageInfoState: StageInfoState
    var popupType: PopupType?
    var distanceUnitType: DistanceUnitType

    var needShowRuns: Bool {
        switch stageTypeSelected {
            case .specialStage, .shakedown:
                return true
            default:
                return false
        }
    }
    
    var showResumeButton: Bool {
        return (lastShownPage != 1)
    }
    
    var lastShownPage: Int {
        guard let lastShownPageID = document.noteData?.lastShownPage,
              let indexOfPage = document.noteData?.canvases.firstIndex(where: { $0.id == lastShownPageID }) else {
            return 1
        }
        return indexOfPage + 1
    }

    // MARK: - Private properties
    private var cancellables = Set<AnyCancellable>()
    private var navigationRouter: NavigationRouter?
    private var savedDocument: DocumentData
    private var document: DocumentData
    private var savedStageName: String = ""
    private var isLoadingDocument: Bool = true
    private var isBackFromNotes: Bool = false
    private var safeAreaSize: EdgeInsets = .init(top: 0, leading: 0, bottom: 0, trailing: 0)
    private let fileExtension = ".\(FileType.pdf.rawValue)"
    
    private var areAllFieldsValid: Bool {
        yearError = fieldYearValidation()
        championshipError = fieldChampionshipValidation()
        rallyError = fieldRallyValidation()
        stageNameError = documentNameValidation()
        distanceError = fieldDistanceValidation()

        print("## yearError: " + (yearError ?? "nil"))
        print("## championshipError: " + (championshipError ?? "nil"))
        print("## rallyError: " + (rallyError ?? "nil"))
        print("## stageNameError: " + (stageNameError ?? "nil"))
        print("## distanceError: " + (distanceError ?? "nil"))
        print("## stageTypeSelected: " + (stageTypeSelected?.toString ?? "nil"))
        print("## isStageTypeSelectedValid: " + (isStageTypeSelectedValid ? "TRUE" : "FALSE"))

        return yearError == nil &&
        championshipError == nil &&
        rallyError == nil &&
        stageNameError == nil &&
        distanceError == nil &&
        stageTypeSelected != nil &&
        isStageTypeSelectedValid
    }

    private var isStageTypeSelectedValid: Bool {
        (stageTypeSelected == .specialStage && coverState.areAllStagesValid()) ||
        stageTypeSelected == .test ||
        stageTypeSelected == .notebook ||
        (stageTypeSelected == .shakedown && coverState.areAllStagesValid())
    }

    // MARK: - Initializers
    init(document: DocumentData) {
        self.savedDocument = document
        self.document = document

        // Check if need update Document Stage name with changed Document URL file name
        if let stageName = self.document.fileUrl?.deletingPathExtension().lastPathComponent,
           self.document.stageData.name.isEmptyOrNil == false {

            if self.document.stageData.name?.compare(stageName) != .orderedSame {
                self.document.stageData.name = stageName
            }

            savedStageName = stageName
        }

        distanceUnitType = self.document.settingsData?.distanceUnitType ?? .km
        coverState = CoverState(
            stageData: self.document.stageData,
            splitsData: self.document.noteData?.splits,
            distanceUnit: distanceUnitType)
        stageInfoState = StageInfoState(stageInfo: self.document.stageData.stageInfo)
        updateDocument(stageData: self.document.stageData)

        setObservers()
    }

    // MARK: - Public functions
    func onViewAppear(router: NavigationRouter,
                      safeAreaSize: EdgeInsets) {
        navigationRouter = router
        isLoadingDocument = true
        self.safeAreaSize = safeAreaSize

        if isBackFromNotes,
           let documentURL = document.fileUrl {
            coverState.splitsToCompareSelected = nil
            loadDocument(documentURL)
        } else {
            isLoadingDocument = false
        }

        isBackFromNotes = false
    }

    func onPopupCancel() {
        popupType = nil
        showPopup = false
    }
    
    func onBackPressed() {
        updateCoverInfo()
        updateStageInfo()
        if savedDocument != document || savedStageName.compare(document.stageData.name ?? "") != .orderedSame {
            showPopup(.saveOrContinue)
        } else {
            navigationRouter?.back()
        }
    }
    
    func onSOSPressed() {
        showSOS.toggle()
    }
    
    func onOKPressed() {
        showOK.toggle()
    }

    func onConfirmSaveAndBack() {
        onPopupCancel()
        updateCoverInfo()
        updateStageInfo()

        if areAllFieldsValid {
            Task { [weak self] in
                await self?.saveDocument()
                self?.navigationRouter?.back()
            }
        } else {
            navigationRouter?.back()
        }
    }

    func onConfirmBack() {
        onPopupCancel()
        navigationRouter?.back()
    }

    func onSelectStageType(_ stageType: StageType) {
        stageTypeSelected = stageType
        coverState.isCreateDocumentEnable = areAllFieldsValid
        coverState.onStageTypeSelected(for: stageType)
    }

    func onStageInfoUpdated() {
        updateCoverInfo()
        updateStageInfo()

        if areAllFieldsValid {
            Task { [weak self] in
                await self?.saveAndUpdateDocument()
            }
        }
    }

    func isStageTypeSelected(_ stageType: StageType) -> Bool {
        stageTypeSelected == stageType
    }

    func isDocumentPortrait() -> Bool {
        if document.settingsData?.modeN.orientation != .portrait ||
            document.settingsData?.modeR.orientation != .portrait
        {
            showMessage(.init(title: .alertTitle,
                              detail: .msgExportDocumentOrientationWarning,
                              type: .info))
            
            onPopupCancel()
            
            return false
        }
        return true
    }
    
    func onCreateDocumentPressed() {
        updateCoverInfo()
        updateStageInfo()
        guard areAllFieldsValid else {
            showMessage(.init(title: .msgCreateDocumentTitle.uppercased(),
                              detail: .msgCreateDocumentError,
                              type: .error))
            return
        }

        createDocument()
    }

    func onExportToPDFPressed() {
        if areAllFieldsValid {
            showPopup(.exportToPDF(document: document))
        } else {
            showMessage(.init(title: .msgExportDocumentTitle,
                              detail: .msgExportDocumentErrorData,
                              type: .error))
        }
    }

    func onExportToPDFConfirm(_ destination: URL?) {
        updateCoverInfo()
        updateStageInfo()

        if areAllFieldsValid, let url = destination {
            showLoadingExport.toggle()
            exportDocumentPDF(to: url)
        } else {
            showMessage(.init(title: .msgExportDocumentTitle,
                              detail: .msgExportDocumentErrorData,
                              type: .error))
        }

        onPopupCancel()
    }

    func onStartNotesPressed(_ goFirstPage: Bool) {
        updateCoverInfo()
        updateStageInfo()

        if areAllFieldsValid {
            switch document.stageData.coverData?.type {
                case .specialStage, .shakedown:
                    guard let selectedRun = self.coverState.stageRunSelected() else { return }
                    navigateToNotes(with: selectedRun, goFirstPage)

                case .test, .notebook:
                    navigateToNotes(with: .init(name: document.stageData.name ?? document.stageData.rally,
                                                distance: document.stageData.distance ?? 0.0),
                                    goFirstPage)

                default:
                    break
            }
        } else {
            showMessage(.init(title: .msgInvalidDataTitle,
                              detail: .msgSaveDocumentErrorData,
                              type: .error))
        }
    }

    // MARK: - Private functions
    private func setObservers() {
        Publishers.MergeMany(
            $year,
            $championship,
            $rally,
            $stageName,
            $distance,
            $driverName,
            $carName
        )
        .compactMap { [weak self] _ in
            if !(self?.isLoadingDocument ?? false) {
                return self?.areAllFieldsValid ?? false
            } else {
                return nil
            }
        }
        .assign(to: \.coverState.isCreateDocumentEnable,
                on: self)
        .store(in: &cancellables)
    }

    private func loadDocument(_ documentUrl: URL, showMessage: Bool = false) {
        Task { [weak self] in
            guard let document = await self?.getDocumentDataUseCase.document(for: documentUrl) else {
                return
            }

            self?.isLoadingDocument = true
            self?.savedDocument = document
            self?.document = document
            self?.coverState.splitsData = document.noteData?.splits
            self?.updateDocument(stageData: document.stageData)
            self?.isLoadingDocument = false
        }
    }

    private func createDocument() {
        Task { [weak self] in
            if let documentSaved = await self?.saveDocument() {
                self?.document = documentSaved
                self?.updateDocument(stageData: documentSaved.stageData)
                self?.savedStageName = documentSaved.stageData.name ?? ""
            }
        }
    }

    private func updateDocument(stageData: StageData) {
        document.stageData = stageData

        if let splitsData = coverState.splitsData {
            document.noteData?.splits = splitsData
        }
        coverState.update(stageFilename: stageName,
                          stageData: stageData,
                          splitsData: document.noteData?.splits)
        updateViewData(for: stageData)
        updateDocumentState()
    }

    private func updateDocumentState() {
        isDocumentCreated = document.creationDate != nil
    }

    private func updateViewData(for stageData: StageData?) {
        stageName = (stageData?.name ?? stageName)

        year = stageData?.year ?? ""
        championship = (stageData?.championship ?? "").uppercased()
        rally = (stageData?.rally ?? "").uppercased()
        distance = stageData?.distance?.formattedDistanceWithoutUnits ?? ""
        driverName = (stageData?.driver ?? "").capitalized
        carName = (stageData?.car ?? "").capitalized

        stageTypeSelected = stageData?.coverData?.type
    }

    private func updateCoverInfo() {
        guard let stageType = stageTypeSelected else { return }
        var stageData = document.stageData

        if stageData.coverData == nil {
            stageData.coverData = CoverData(type: stageType)
        }

        stageData.year = year
        stageData.championship = championship
        stageData.rally = rally
        stageData.distance = distance.mapToDistance
        stageData.driver = driverName
        stageData.car = carName
        
        stageData.coverData?.type = stageType
        stageData.coverData?.stageRuns = coverState.stageRunsData()

        stageData.name = stageName
        updateDocument(stageData: stageData)
    }

    private func updateStageInfo() {
        var stageData = document.stageData
        if stageData.stageInfo == nil {
            stageData.stageInfo = StageInfoData(
                ratings: getStageInfoDefaultsUseCase.stageInfoRatings,
                tyresElections: getStageInfoDefaultsUseCase.stageInfoTyresElections,
                tyresPressuresAndTemperatures: getStageInfoDefaultsUseCase.stageInfoTyresPressuresAndTemperatures
            )
        }

        stageData.stageInfo?.description = stageInfoState.stageDescription
        stageData.stageInfo?.ratings = stageInfoState.stageRatingsUpdated()
        stageData.stageInfo?.tyresElections = stageInfoState.stageTyresElectionsUpdated()
        stageData.stageInfo?.tyresPressuresAndTemperatures = stageInfoState.stageTyresPressuresAndTemperaturesUpdated()
        stageData.stageInfo?.audioFiles = stageInfoState.stageAudioFiles
        document.stageData = stageData
    }

    @discardableResult
    private func saveDocument() async -> DocumentData? {
        let result = await saveDocumentUseCase.save(for: document)

        switch result {
            case .success(let savedDocument):
                let isNewlyCreatedDocument = self.savedDocument.creationDate == nil && savedDocument.creationDate != nil

                showMessage(.init(title: .msgSaveDocumentTitle,
                                  detail: .msgSaveDocumentSuccess,
                                  type: .success))

                if !savedDocument.filename.isEmptyOrNil && !self.savedDocument.filename.isEmptyOrNil &&
                    savedDocument.filename?.compare(self.savedDocument.filename ?? "") != .orderedSame {
                    // Update possible Active Document name if needed
                    NotificationCenter.default.post(name: Notification.notificationArchiveChanged,
                                                    object: nil,
                                                    userInfo: [Notification.keyNotificationFromURL: self.savedDocument.fileUrl as Any,
                                                               Notification.keyNotificationToURL: savedDocument.fileUrl as Any])
                }

                if isNewlyCreatedDocument {
                    NotificationCenter.default.post(name: Notification.notificationArchiveUpdated,
                                                    object: nil)
                }

                self.savedDocument = savedDocument
                return savedDocument

            case .failure(let error):
                switch error {
                    case .documentAlreadyExists:
                        showMessage(.init(title: .msgSaveDocumentTitle,
                                          detail: .msgSaveDocumentErrorDuplicate,
                                          type: .error))
                        return nil

                    case .otherError:
                        showMessage(.init(title: .msgSaveDocumentTitle,
                                          detail: .msgSaveDocumentErrorFields,
                                          type: .error))
                        return nil
                }

            case .none:
                return nil
        }
    }

    private func saveAndUpdateDocument() async {
        guard let documentSaved = await saveDocument() else { return }
        document = documentSaved
    }

    private func exportDocumentPDF(to url: URL) {
        Task { [weak self] in
            guard self?.document != nil else { return }
            await self?.exportToPdf(for: url)
            self?.showLoadingExport = false
        }
    }

    private func navigateToNotes(with stageRunSelected: StageRunData, _ goFirstPage: Bool) {
        Task { [weak self] in
            await self?.saveAndUpdateDocument()

            guard let document = self?.document else { return }
            var parameters: NavigationParameters = [.document: document,
                                                    .stageRunSelected: stageRunSelected,
                                                    .safeArea: self?.safeAreaSize ?? .init(top: 0, leading: 0, bottom: 0, trailing: 0),
                                                    .goFirstPage: goFirstPage]
            if let splitsToCompareSelected = self?.coverState.splitsToCompareSelected {
                parameters[.splitsToCompare] = splitsToCompareSelected
            }

            self?.isBackFromNotes = true
            self?.navigationRouter?.push(to: .notes,
                                         with: parameters)
        }
    }

    private func showMessage(_ data: MessageBannerView.BannerData) {
        messageBannerData = data
        showMessageBanner = true
    }

    private func showPopup(_ type: PopupType) {
        popupType = type
        showPopup = true
    }
}

// MARK: Export to PDF
extension DocumentState {
    private func renderImageToPDF(coverView: some View) -> UIImage {
        
        let renderer = ImageRenderer(content: coverView)
        renderer.scale = 2
        
        if let uiImage = renderer.uiImage {
            let data = uiImage.pngData()
            return UIImage(data: data!) ?? UIImage()
        }
        return UIImage()
    }
    
    private func createCoverPage() async -> UIImage {
        let coverView = PDFFieldsCoverView(document: document)
            .frame(
                width: Constants.pdfImageRect.width,
                height: Constants.pdfImageRect.height
            )

        return renderImageToPDF(coverView: coverView)
    }

    private func createNotesHeader(coverData: CoverData?) async -> UIImage {
        let currentStages = coverData?.stageRuns.compactMap {
            $0.num
        }.joined(separator: "/") ?? ""
        let firstStageRun = coverData?.stageRuns.first

        let notesHeader = PDFNotesHeaderView(
            currentStage: currentStages,
            name: firstStageRun?.name ?? document.stageData.name ?? "",
            description: firstStageRun?.distance.formattedDistance(distanceUnitType.rawValue) ?? document.stageData.distance?.formattedDistance(distanceUnitType.rawValue) ?? ""
        )
        .frame(
            width: Constants.pdfImageRect.width,
            height: 80
        )

        return renderImageToPDF(coverView: notesHeader)
    }

    private func createNotePageImage(settingsData: SettingsData, currentIndex: Int, totalCount: Int) -> UIImage {
        let counterType = settingsData.modeN.pageCounterType
        let pageNumberAlignment = settingsData.modeN.pageNumberAlignment

        let notesPageCounter = PDFNotePageCounterView(
            currentIndex: currentIndex,
            canvasCount: totalCount,
            pageCounterAlignment: pageNumberAlignment.alignment,
            pageCounterDirection: counterType
        )
        .frame(
            width: Constants.pdfImageRect.width,
            height: Constants.pdfImageRect.height
        )

        return renderImageToPDF(coverView: notesPageCounter)
    }

    private func createNoteLinesImage(lineConfiguration: NoteLinesConfiguration) async -> UIImage {
        guard let canvasSize = document.noteData?.canvasSize else { return UIImage() }

        var lineConfiguration = lineConfiguration
        lineConfiguration.selectedLine = nil
        let linesView = LinesView(
            lineHeigth: canvasSize.height / CGFloat(lineConfiguration.lines),
            lineConfiguration: lineConfiguration
        )
        .frame(width: canvasSize.width)

        return ImageRenderer(content: linesView).uiImage ?? UIImage()
    }

    private func createNoteDrawingImages(canvases: [CanvasData]) async -> [UIImage] {
        guard let savedNoteData = document.noteData else { return [] }

        let stream = AsyncStream(UIImage.self) { continuation in
            canvases.forEach { canvasData in
                let drawingImage = (try? PKDrawing(data: canvasData.data))?.image(from: savedNoteData.canvasSize.cgRect,
                                                                                  scale: 1.0) ?? UIImage()
                let stamps = canvasData.iconStamps ?? []
                
                // Composite icon stamps on top of drawing if any exist
                if stamps.isEmpty {
                    continuation.yield(drawingImage)
                } else {
                    let rect = savedNoteData.canvasSize.cgRect
                    let renderer = UIGraphicsImageRenderer(size: rect.size)
                    let compositeImage = renderer.image { context in
                        drawingImage.draw(in: CGRect(origin: .zero, size: rect.size))
                        for stamp in stamps {
                            if let iconImage = UIImage(named: stamp.assetName) {
                                if IconStampData.shouldRenderWithOriginalColor(assetName: stamp.assetName) {
                                    iconImage.draw(in: stamp.frame)
                                } else {
                                    let tintedImage = iconImage.withTintColor(.darkGray, renderingMode: .alwaysTemplate)
                                    tintedImage.draw(in: stamp.frame)
                                }
                            }
                        }
                    }
                    continuation.yield(compositeImage)
                }
            }
            continuation.finish()
        }

        var images: [UIImage] = []
        for await image in stream {
            images.append(image)
        }

        return images
    }
    
    private func createNoteImportImages(canvases: [CanvasData]) async -> [UIImage] {
        guard let savedNoteData = document.noteData else { return [] }

        let stream = AsyncStream(UIImage.self) { continuation in
            canvases.forEach { canvasData in
                let image = UIImage(data: canvasData.image ?? Data())
                let imageResize = image?.resize(to: savedNoteData.canvasSize, contentMode: .contentFill)
                
                continuation.yield(imageResize ?? UIImage())
            }
            continuation.finish()
        }

        var images: [UIImage] = []
        for await image in stream {
            images.append(image)
        }

        return images
    }
    
    private func createNoteSplits(splits: SplitData, lineConfiguration: NoteLinesConfiguration) async -> [UIImage] {
        guard let canvasSize = document.noteData?.canvasSize else { return [] }
        guard let canvases = document.noteData?.canvases else { return [] }

        let splits = splits
        let lineConfiguration = lineConfiguration

        let stream = AsyncStream(UIImage.self) { continuation in
            canvases.forEach { canvasData in
                let splitView = SplitsView(
                    lineHeigth: canvasSize.height / CGFloat(lineConfiguration.lines),
                    contentHeight: canvasSize.height,
                    lineConfiguration: lineConfiguration,
                    splits: splits.noteSplits.filter { $0.pageId == canvasData.id },
                    onTapped: { id in },
                    onDelete: { id in },
                    onMove: { id, direction in }
                )
                    .frame(width: canvasSize.width)
                
                continuation.yield(ImageRenderer(content: splitView).uiImage ?? UIImage())
            }
            continuation.finish()
        }

        var images: [UIImage] = []
        for await image in stream {
            images.append(image)
        }

        return images
    }
    
    private func mountImages(
        _ background: UIImage,
        _ image: UIImage,
        _ overlay: UIImage,
        _ splits: UIImage?,
        _ header: UIImage?,
        _ pageCounter: UIImage?) -> UIImage?
    {
        UIGraphicsBeginImageContextWithOptions(Constants.pdfImageRect.size, false, 0.0)

        let headerHeight = (((header?.size.height ?? 0)*Constants.pdfImageRect.size.width)/(header?.size.width ?? 1))
        
        // Draw background and overlay using background's size
        let size: CGSize = .init(width: Constants.pdfImageRect.size.width,
                                 height: Constants.pdfImageRect.size.height - headerHeight)

        background.draw(in: CGRect(origin: .init(x: 0, y: headerHeight), size: size))
        image.draw(in: CGRect(origin: .init(x: 0, y: headerHeight), size: size))
        overlay.draw(in: CGRect(origin: .init(x: 0, y: headerHeight), size: size))
        splits?.draw(in: CGRect(origin: .init(x: 0, y: headerHeight), size: size))
        pageCounter?.draw(in: CGRect(origin: .init(x: 0, y: headerHeight), size: size))

        if let headerImage = header {
            // Draw header using Constants.pdfImageRect size
            headerImage.draw(in: CGRect(origin: .zero, size: CGSize(width: Constants.pdfImageRect.size.width, height: headerHeight)))
        }

        // Get the final merged image from the context
        let mergedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return mergedImage
    }

    private func exportToPdf(for exportFolder: URL) async {
        guard let filename = document.filenameWithStage else {
            showMessage(.init(title: .msgExportDocumentTitle,
                              detail: .msgExportDocumentErrorFilename,
                              type: .error))
            return
        }

        // Genera la cabecera, las líneas y otras configuraciones comunes
        var lineImage = UIImage()
        if let pageSettings = document.settingsData?.modeN.pageSettings {
            lineImage = await createNoteLinesImage(lineConfiguration: linesCofigurations(with: pageSettings, mode: .N))
        }

        var notesHeader: UIImage? = nil
        if let coverData = document.stageData.coverData {
            notesHeader = await createNotesHeader(coverData: coverData)
        }
        
        let totalPages = document.noteData?.canvases.count ?? 0
        let pagesPerBlock = Constants.exportPDFBlockSize

        // URL temporal para almacenar el PDF en el dispositivo local
        let formattedFilename = filename.trimmingCharacters(in: .whitespacesAndNewlines).appending(fileExtension)
        let tempPdfUrl = FileManager.default.temporaryDirectory.appending(path: formattedFilename)
        
        var splitsImages: [UIImage] = []
        if let splits = document.noteData?.splits {
            if let pageSettings = document.settingsData?.modeN.pageSettings {
                splitsImages = await createNoteSplits(splits: splits, lineConfiguration: linesCofigurations(with: pageSettings, mode: .N))
            }
        }

        for block in stride(from: 0, to: totalPages, by: pagesPerBlock) {
            let end = min(block + pagesPerBlock, totalPages)
            let canvasesBlock = Array(document.noteData?.canvases[block..<end] ?? [])
            let splitsImageBlock = Array(splitsImages[block..<end])

            let importImages = await createNoteImportImages(canvases: canvasesBlock)
            let notesImages = await createNoteDrawingImages(canvases: canvasesBlock)
            
            var mountedImages = notesImages.enumerated().map { index, noteImage in
                var pageCounterImage: UIImage? = nil
                if let settingsData = document.settingsData {
                    pageCounterImage = createNotePageImage(settingsData: settingsData,
                                                           currentIndex: block + index + 1,
                                                           totalCount: totalPages)
                }
                let importImage = importImages[index]
                let splitsImage = splitsImageBlock[index]
                return mountImages(lineImage, importImage, noteImage, splitsImage, notesHeader, pageCounterImage)
            }.compactMap { $0 }

            // Si es la primera iteración, añade la portada
            if block == 0 {
                let coverImage = await createCoverPage()
                mountedImages.insert(coverImage, at: 0)
            }

            // Guardar el bloque de imágenes en el PDF temporal
            await exportNoteUseCase.savePdfBlock(mountedImages: mountedImages, to: tempPdfUrl, append: block > 0)
            
            // Liberar las imágenes del bloque después de procesarlas
            mountedImages.removeAll()
        }

        // Una vez procesado todo, sube el PDF completo al cloud
        await uploadAndHandlePdf(tempPdfUrl: tempPdfUrl, exportFolder: exportFolder, filename: filename)
    }

    private func uploadAndHandlePdf(tempPdfUrl: URL, exportFolder: URL, filename: String) async {
        let pdfURLExported = await exportNoteUseCase.uploadPdfToCloud(
            pdfUrl: tempPdfUrl,
            exportFolder: exportFolder,
            fileName: filename)

        if pdfURLExported != nil {
            showMessage(.init(title: .msgExportDocumentTitle,
                              detail: .msgExportDocumentSucces,
                              type: .success))
        } else {
            showMessage(.init(title: .msgExportDocumentTitle,
                              detail: .msgExportDocumentError,
                              type: .error))
        }
    }
    
    private func linesCofigurations(with pageSettings: PageSettings, mode noteMode: NoteModeType) -> NoteLinesConfiguration {
        .init(
            lines: document.settingsData?.pageLines ?? Constants.settingsDefaultLines,
            lineWidth: pageSettings.lineWidth,
            lineColor: pageSettings.lineColor,
            selectedLine: nil,
            selectedColor: Color.clear,
            pageBackgroundColor: pageSettings.backgroundColor,
            isGridActive: pageSettings.isGridActive,
            gridColor: pageSettings.gridColor,
            gridWidth: pageSettings.gridWidth
        )
    }
}

// MARK: - Extension Validations
extension DocumentState {
    private func fieldYearValidation() -> String? {
        if year.isNotEmpty,
           let year = Int(year),
           year > 2000 && year < 2100  {
            return nil
        } else {
            return .fieldErrorInvalidFormat
        }
    }

    private func fieldChampionshipValidation() -> String? {
        if championship.isNotEmpty && championship.count > 1 {
            return nil
        } else {
            return .fieldErrorInvalidFormat
        }
    }

    private func fieldRallyValidation() -> String? {
        if rally.isNotEmpty && rally.count > 2 {
            return nil
        } else {
            return .fieldErrorInvalidFormat
        }
    }

    private func documentNameValidation() -> String? {
        if stageName.isNotEmpty && stageName.validate(with: String.regexStageName) {
            return nil
        } else {
            return .fieldErrorInvalidFormat
        }
    }

    private func fieldDistanceValidation() -> String? {
        if distance.isNotEmpty && distance.mapToDistance != nil {
            return nil
        } else {
            return .fieldErrorInvalidFormat
        }
    }
}
