// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit

protocol CanvasStateDelegate: AnyObject {
    var document: DocumentData { get }
    var notesMode: NoteModeType { get }

    func dispatchShowAddAnimation()
    func dispatchShowLoading(_ show: Bool)
    @discardableResult func saveDataAndUpdate(with notesData: NoteData) async -> DocumentData?
    func saveData(with notesData: NoteData) async
    func restoreUndoManager()
}

@MainActor
final class CanvasState: ObservableObject {
    // MARK: - Injected Propeties
    @Injected private var getDocumentUseCase: GetDocumentDataUseCaseProtocol

    // MARK: Published Propeties
    @Published var canvases: [CanvasViewData] = .init()
    @Published var currentTool: CanvasTool
    @Published var currentMagicTool: CanvasTool?
    @Published var splits: [SplitTimeConfiguration] = .init()
    @Published var lineConfiguration: NoteLinesConfiguration = .init()
    @Published var pageCounterPosition: Alignment = .topLeading
    @Published var pageCounterDirection: PageCounterType = .foward
    @Published var pageGoTo: UUID? = nil
    @Published var pageCurrentOffset: CGFloat = .zero
    @Published var pendingIconStamp: UIImage? = nil
    @Published var recolorColor: UIColor? = nil
    
    // MARK: - Public properties
    let headerViewSize: CGFloat = 312
    
    weak var delegate: CanvasStateDelegate?
    var canvasPageHeight: CGFloat = UIScreen.main.portraitHeight
    var canvasPageWidth: CGFloat = UIScreen.main.portraitWidth
    var visibleCanvasPageHeight: CGFloat = UIScreen.main.portraitHeight
    var currentPage: UUID? = nil
    var goFirstPage: Bool = false
    var comeFromPreviousPage: Bool = true
    var canvasVerticalSpacing: CGFloat? = nil
    var canvasHorizontalSpacing: CGFloat? = nil
    var isAddSplitTapped: Bool = false
    var finishSplit: SplitTimeConfiguration?
    var lineConfigurationN: NoteLinesConfiguration?
    var lineConfigurationR: NoteLinesConfiguration?
    var lineConfigurationP: NoteLinesConfiguration?
    var viewSafeAreaSize: EdgeInsets
    var isAddingPage: Bool = false

    var notesMode: NoteModeType {
        delegate?.notesMode ?? .N
    }

    var scrollMode: CanvasScrollType {
        switch notesMode {
            case .N:
                return delegate?.document.settingsData?.modeN.scrollType ?? .fullPage
            case .R:
                return delegate?.document.settingsData?.modeR.scrollType ?? .roll
            case .P:
                return delegate?.document.settingsData?.modeP.scrollType ?? .fullPage
        }
    }

    var settingsOrientation: SimpleOrientation {
        switch notesMode {
            case .N:
                return delegate?.document.settingsData?.modeN.orientation ?? .portrait
            case .R:
                return delegate?.document.settingsData?.modeR.orientation ?? .portrait
            case .P:
                return delegate?.document.settingsData?.modeP.orientation ?? .portrait
        }
    }
    
    var lineWidthForCurrentTool: Int {
        switch currentTool.type {
            case .inkingTool, .inkingCorrectorTool:
                return currentTool.indexSizeSelectedValue
                
            default:
                return 0
        }
    }

    var noteSettings: NoteSettings? {
        switch notesMode {
            case .N:
                return delegate?.document.settingsData?.modeN
            case .R:
                return delegate?.document.settingsData?.modeR
            case .P:
                return delegate?.document.settingsData?.modeP
        }
    }

    var notesLineConfiguration: NoteLinesConfiguration? {
        switch notesMode {
            case .N:
                return lineConfigurationN
            case .R:
                return lineConfigurationR
            case .P:
                return lineConfigurationP
        }
    }

    var canvasCount: Int {
        canvases.count
    }

    var canvasLastIndex: Int {
        canvasCount - 1
    }

    var settings: SettingsData? {
        delegate?.document.settingsData
    }

    var pageCounterAlignmentSettings: PageCounterAlignment {
        noteSettings?.pageNumberAlignment ?? .bottomTrailing
    }

    var pageCounterTypeSettings: PageCounterType {
        noteSettings?.pageCounterType ?? .foward
    }

    var documentSettingDefaultTool: CanvasTool? {
        noteSettings?.toolsSettings.first as? CanvasTool
    }

    var estimatedCanvasHeight: CGFloat {
        let headerSize = UIScreen.main.portraitSize.proportionalHeight(with: headerViewSize)
        let calculatedCanvasHeight = (UIScreen.main.portraitHeight - headerSize) - (viewSafeAreaSize.verticalSafeArea)
        return calculatedCanvasHeight
    }

    // MARK: - Initializers
    init(
        viewSafeAreaSize: EdgeInsets,
        delegate: CanvasStateDelegate? = nil
    ) {
        self.viewSafeAreaSize = viewSafeAreaSize
        self.delegate = delegate
        self.currentTool = .init(type: .inkingTool)

        initCanvasData()
    }

    func onBack() {
        delegate = nil
    }

    // MARK: - Private functions
    func initCanvasData() {
        let documentSize = defaultDocumentCanvasSize(from: delegate?.document.noteData)
        // Update canvas width & height
        canvasPageWidth = documentSize.width
        canvasPageHeight = documentSize.height

        Task { [weak self] in
            if let noteData = self?.delegate?.document.noteData {
                var calculatedNoteData = noteData
                if noteData.deviceSize != UIScreen.main.portraitSize {
                    // If open a document created in other device with different size
                    calculatedNoteData = await self?.prepareCanvasFromOtherDevice(noteData) ?? noteData

                    // Update canvas with calculated width & height
                    let calculatedDocumentSize = self?.defaultDocumentCanvasSize(from: calculatedNoteData) ?? .zero
                    self?.canvasPageWidth = calculatedDocumentSize.width
                    self?.canvasPageHeight = calculatedDocumentSize.height
                }

                self?.initNoteData(calculatedNoteData)
            } else {
                self?.createInitialCanvases()
                await self?.saveDataAndUpdate()
                await self?.prepareCanvasScale()
            }
        }
    }

    func initNoteData(_ noteData: NoteData) {
        parseCanvasesData(from: noteData)
    }

    func initNoteMode(_ notesMode: NoteModeType) {
        update(notesMode: notesMode)
    }

    func defaultDocumentCanvasSize(from noteData: NoteData?) -> CGSize {
        let defaultSize: CGSize = .init(width: UIScreen.main.portraitWidth,
                                        height: estimatedCanvasHeight)

        guard let noteData else { return defaultSize }
        return switch noteData.canvasOrientation {
            case .portrait:
                noteData.canvasSize == .zero ? defaultSize : noteData.canvasSize

            case .landscape:
                if let documentCanvasSize = noteData.canvasLandscapeSize, documentCanvasSize != .zero {
                    documentCanvasSize
                } else {
                    defaultSize
                }
        }
    }

    func prepareCanvasScale() async  {
        guard let noteData = delegate?.document.noteData else { return }
        delegate?.dispatchShowLoading(true)

        if noteData.deviceSize != UIScreen.main.portraitSize {
            // If open a document created in other device with different size
            let calculatedNoteData = await prepareCanvasFromOtherDevice(noteData)
            initNoteData(calculatedNoteData)
        } else if settingsOrientation != noteData.canvasOrientation {
            // If change document orientation
            let calculatedNoteData = await prepareCanvasForOrientationChanged(noteData)
            initNoteData(calculatedNoteData)
        } else {
            // Update canvas spacing/paddings
            switch noteData.canvasOrientation {
                case .portrait:
                    // Calculate protrait canvas paddings/spacings
                    calculateCanvasPortraitSpacing(
                        documentPageSize: noteData.canvasSize,
                        currentCanvasEstimatedHeight: estimatedCanvasHeight
                    )

                case .landscape:
                    var canvasLandscapeSize: CGSize? = nil
                    if lineConfiguration.lines == noteData.canvasLandscapeLinesNumber,
                       let landscapeSize = noteData.canvasLandscapeSize, landscapeSize != .zero {
                        canvasLandscapeSize = noteData.canvasLandscapeSize
                    } else {
                        canvasLandscapeSize = await prepareCanvasForOrientationChanged(noteData).canvasLandscapeSize
                    }

                    guard let canvasSize = canvasLandscapeSize else { return }
                    // Calculate landscape canvas paddings/spacings
                    calculateCanvasLandscapeSpacing(
                        landscapeWidth: canvasSize.width,
                        linesVisiblesHeight: calculateLinesVisiblesHeight(for: canvasSize.height)
                    )
            }
        }

        delegate?.dispatchShowLoading(false)
    }
    
    // MARK: - Icon Stamp
    
    /// Immediately inserts an icon image into the current visible canvas page's drawing.
    /// The icon is placed at the center of the visible canvas area.
    func insertIconStamp(_ image: UIImage) {
        // Find the current visible canvas page
        let canvasData: CanvasViewData?
        if let pageId = currentPage {
            canvasData = canvases.first(where: { $0.id == pageId })
        } else {
            canvasData = canvases.first
        }
        
        guard let targetCanvas = canvasData else { return }
        
        let stampSize: CGFloat = 50
        // Place at center of the canvas page
        let centerX = canvasPageWidth / 2
        let centerY = canvasPageHeight / 2
        let origin = CGPoint(x: centerX - stampSize / 2, y: centerY - stampSize / 2)
        
        // Create PKStrokes from the icon image
        var strokes = generateStrokesFromIcon(image, size: stampSize, at: origin)
        
        // Fallback: if image-to-stroke conversion produced nothing,
        // create a visible placeholder rectangle so user gets feedback
        if strokes.isEmpty {
            strokes = createFallbackIconStrokes(size: stampSize, at: origin)
        }
        
        guard !strokes.isEmpty else { return }
        
        // Append strokes to the existing drawing and trigger update
        var drawing = targetCanvas.canvasRendition
        drawing.strokes.append(contentsOf: strokes)
        targetCanvas.canvasRendition = drawing
        
        // Force objectWillChange to notify SwiftUI
        objectWillChange.send()
    }
    
    /// Generates PKStrokes representing the icon by rendering it into a bitmap
    /// and tracing visible pixels as pen strokes.
    private func generateStrokesFromIcon(_ image: UIImage, size: CGFloat, at origin: CGPoint) -> [PKStroke] {
        let resolution: Int = 64
        let renderSize = CGSize(width: resolution, height: resolution)
        
        // CRITICAL: Render onto a CLEAR (transparent) background and detect alpha.
        // This works reliably with both template and original-rendering images.
        UIGraphicsBeginImageContextWithOptions(renderSize, false, 1.0)
        guard let ctx = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return []
        }
        
        // Clear the context (transparent)
        ctx.clear(CGRect(origin: .zero, size: renderSize))
        
        // Draw the image as dark gray using template rendering
        // This ensures we get visible pixels regardless of the asset type
        ctx.setBlendMode(.normal)
        let tintColor = UIColor.darkGray
        tintColor.setFill()
        
        // Draw the image
        let drawRect = CGRect(origin: .zero, size: renderSize)
        image.draw(in: drawRect)
        
        // If the image is a template image, we need to fill with color
        // Re-draw using template mode to ensure we get colored pixels
        ctx.setBlendMode(.sourceIn)
        ctx.setFillColor(tintColor.cgColor)
        ctx.fill(drawRect)
        
        guard let renderedImage = UIGraphicsGetImageFromCurrentImageContext(),
              let cgImage = renderedImage.cgImage else {
            UIGraphicsEndImageContext()
            return []
        }
        UIGraphicsEndImageContext()
        
        let width = cgImage.width
        let height = cgImage.height
        
        // Create a bitmap context to read pixel data
        let bytesPerRow = width * 4
        guard let bitmapContext = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return [] }
        
        bitmapContext.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let pixelBuffer = bitmapContext.data else { return [] }
        let pixels = pixelBuffer.bindMemory(to: UInt8.self, capacity: width * height * 4)
        
        var strokes: [PKStroke] = []
        let scanStep = 1
        let scaleX = size / CGFloat(width)
        let scaleY = size / CGFloat(height)
        let penWidth: CGFloat = max(1.0, scaleX * 1.8)
        
        // Scan row by row — group consecutive visible (alpha > 0) pixels into strokes
        for y in stride(from: 0, to: height, by: scanStep) {
            var points: [PKStrokePoint] = []
            
            for x in stride(from: 0, to: width, by: scanStep) {
                let offset = (y * width + x) * 4
                let alpha = pixels[offset + 3]  // Alpha channel
                
                if alpha > 30 {  // Pixel is visible
                    let canvasX = origin.x + CGFloat(x) * scaleX
                    let canvasY = origin.y + CGFloat(y) * scaleY
                    
                    let point = PKStrokePoint(
                        location: CGPoint(x: canvasX, y: canvasY),
                        timeOffset: TimeInterval(points.count) * 0.001,
                        size: CGSize(width: penWidth, height: penWidth),
                        opacity: 1.0,
                        force: 1.0,
                        azimuth: 0,
                        altitude: .pi / 2
                    )
                    points.append(point)
                } else if points.count >= 2 {
                    // End of visible segment — flush as a stroke
                    let ink = PKInk(.pen, color: .darkGray)
                    let path = PKStrokePath(controlPoints: points, creationDate: Date())
                    strokes.append(PKStroke(ink: ink, path: path))
                    points = []
                } else {
                    points = []
                }
            }
            
            // Flush remaining points in this row
            if points.count >= 2 {
                let ink = PKInk(.pen, color: .darkGray)
                let path = PKStrokePath(controlPoints: points, creationDate: Date())
                strokes.append(PKStroke(ink: ink, path: path))
            }
        }
        
        return strokes
    }
    
    /// Creates a simple rectangle outline as a fallback when image-to-stroke conversion fails.
    private func createFallbackIconStrokes(size: CGFloat, at origin: CGPoint) -> [PKStroke] {
        let penWidth: CGFloat = 2.0
        let ink = PKInk(.pen, color: .darkGray)
        
        // Create 4 sides of a rectangle
        let topLeft = origin
        let topRight = CGPoint(x: origin.x + size, y: origin.y)
        let bottomRight = CGPoint(x: origin.x + size, y: origin.y + size)
        let bottomLeft = CGPoint(x: origin.x, y: origin.y + size)
        
        func makePoint(_ location: CGPoint, timeOffset: TimeInterval) -> PKStrokePoint {
            PKStrokePoint(
                location: location,
                timeOffset: timeOffset,
                size: CGSize(width: penWidth, height: penWidth),
                opacity: 1.0,
                force: 1.0,
                azimuth: 0,
                altitude: .pi / 2
            )
        }
        
        // Top edge
        let topPoints = [makePoint(topLeft, timeOffset: 0), makePoint(topRight, timeOffset: 0.01)]
        let topPath = PKStrokePath(controlPoints: topPoints, creationDate: Date())
        
        // Right edge
        let rightPoints = [makePoint(topRight, timeOffset: 0), makePoint(bottomRight, timeOffset: 0.01)]
        let rightPath = PKStrokePath(controlPoints: rightPoints, creationDate: Date())
        
        // Bottom edge
        let bottomPoints = [makePoint(bottomRight, timeOffset: 0), makePoint(bottomLeft, timeOffset: 0.01)]
        let bottomPath = PKStrokePath(controlPoints: bottomPoints, creationDate: Date())
        
        // Left edge
        let leftPoints = [makePoint(bottomLeft, timeOffset: 0), makePoint(topLeft, timeOffset: 0.01)]
        let leftPath = PKStrokePath(controlPoints: leftPoints, creationDate: Date())
        
        return [
            PKStroke(ink: ink, path: topPath),
            PKStroke(ink: ink, path: rightPath),
            PKStroke(ink: ink, path: bottomPath),
            PKStroke(ink: ink, path: leftPath)
        ]
    }
}
