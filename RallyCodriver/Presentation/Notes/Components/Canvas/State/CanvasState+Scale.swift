// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit

// MARK: - SCALE CANVAS
extension CanvasState {
    // MARK: - Prepare Canvas methods -
    func prepareCanvasForOrientationChanged(_ noteData: NoteData) async -> NoteData {
        canvasHorizontalSpacing = .zero
        canvasVerticalSpacing = .zero
        var calculatedNoteData = noteData

        switch settingsOrientation {
            case .portrait:
                // Change orientation to Portrait
                calculatedNoteData = await prepareCanvasToPortraitOrientation(
                    noteData
                )

            case .landscape:
                // Change orientation to Landscape
                calculatedNoteData = await prepareCanvasToLandscapeOrientation(
                    noteData
                )
        }

        // Update and save document with calculatedNoteData
        await delegate?.saveDataAndUpdate(with: calculatedNoteData)
        return calculatedNoteData
    }

    private func prepareCanvasToPortraitOrientation(_ noteData: NoteData) async -> NoteData {
        let calculatedNoteData = await scaleCanvasFromLandscapeToPortrait(noteData)

        // Update canvas width & height
        canvasPageWidth = calculatedNoteData.canvasSize.width
        canvasPageHeight = calculatedNoteData.canvasSize.height

        // Calculate canvas paddings/spacings
        calculateCanvasPortraitSpacing(
            documentPageSize: calculatedNoteData.canvasSize,
            currentCanvasEstimatedHeight: estimatedCanvasHeight
        )

        return calculatedNoteData
    }

    private func prepareCanvasToLandscapeOrientation(_ noteData: NoteData) async -> NoteData {
        var landscapeCanvasSize = noteData.canvasSize
        var calculatedNoteData = noteData

        if lineConfiguration.lines == noteData.canvasLandscapeLinesNumber,
           let canvasSize = noteData.canvasLandscapeSize {
            landscapeCanvasSize = canvasSize

            canvasHorizontalSpacing = calculateCanvasLandscapeHorizontalPadding(
                availableCanvasWidth: UIScreen.main.portraitHeight,
                landscapeCanvasWidth: landscapeCanvasSize.width
            )

            canvasVerticalSpacing = calculateCanvasLandscapeHeightPadding(
                visibleCanvasHeight: visibleCanvasPageHeight,
                linesVisiblesHeight: calculateLinesVisiblesHeight(for: landscapeCanvasSize.height)
            )
        } else {
            landscapeCanvasSize = await calculateCanvasLandscapeSize(
                noteData
            )

            // Update noteData landscapeSize
            calculatedNoteData.canvasLandscapeSize = landscapeCanvasSize
            calculatedNoteData.canvasLandscapeLinesNumber = lineConfiguration.lines
        }

        calculatedNoteData = await scaleCanvasFromPortraitToLandscape(
            calculatedNoteData,
            landscapeCanvasSize: landscapeCanvasSize
        )

        canvasPageWidth = landscapeCanvasSize.width
        canvasPageHeight = landscapeCanvasSize.height

        return calculatedNoteData
    }

    func prepareCanvasFromOtherDevice(_ noteData: NoteData) async -> NoteData {
        canvasHorizontalSpacing = .zero
        canvasVerticalSpacing = .zero
        var calculatedNoteData = noteData

        if noteData.canvasOrientation == .landscape {
            // Scale canvas to portrait
            calculatedNoteData = await scaleCanvasFromLandscapeToPortrait(noteData)
        }

        // Remove old document canvas landscape size
        calculatedNoteData.canvasLandscapeSize = nil
        calculatedNoteData.canvasLandscapeLinesNumber = nil

        // Call to scalePortraitCanvasSize for scale to different iPad sizes
        calculatedNoteData = await calculatePortraitCanvasFromOtherSize(
            calculatedNoteData,
            currentCanvasEstimatedHeight: estimatedCanvasHeight,
            documentPageSize: calculatedNoteData.canvasSize
        )

        // Update and save document with calculatedNoteData
        await delegate?.saveDataAndUpdate(with: calculatedNoteData)
        return calculatedNoteData
    }

    // MARK: - Calculate Canvas sizes methods -
    func calculateCanvasPortraitSpacing(
        documentPageSize: CGSize,
        currentCanvasEstimatedHeight: CGFloat
    ) {
        // Add horizontal space to canvas for fix aspectRatio
        canvasHorizontalSpacing = UIScreen.main.portraitWidth - documentPageSize.width

        if canvasHorizontalSpacing == 0 {
            // Add vertical space to canvas for fix aspectRatio
            canvasVerticalSpacing = currentCanvasEstimatedHeight - documentPageSize.height
        }

        if (canvasVerticalSpacing ?? 0) < 1 {
            // Discard decimal spacing when have values like '0.492'
            canvasVerticalSpacing = .zero
        }

        if (canvasHorizontalSpacing ?? 0) < 1 {
            // Discard decimal spacing when have values like '0.492'
            canvasHorizontalSpacing = .zero
        }
    }

    func calculateCanvasLandscapeSpacing(landscapeWidth: CGFloat, linesVisiblesHeight: CGFloat) {
        canvasHorizontalSpacing = calculateCanvasLandscapeHorizontalPadding(
            availableCanvasWidth: UIScreen.main.portraitHeight,
            landscapeCanvasWidth: landscapeWidth
        )

        canvasVerticalSpacing = calculateCanvasLandscapeHeightPadding(
            visibleCanvasHeight: visibleCanvasPageHeight,
            linesVisiblesHeight: linesVisiblesHeight
        )
    }

    private func calculateCanvasLandscapeHorizontalPadding(
        availableCanvasWidth: CGFloat,
        landscapeCanvasWidth: CGFloat
    ) -> CGFloat {
        availableCanvasWidth - landscapeCanvasWidth
    }

    private func calculateCanvasLandscapeHeightPadding(
        visibleCanvasHeight: CGFloat,
        linesVisiblesHeight: CGFloat
    ) -> CGFloat {
        visibleCanvasHeight - linesVisiblesHeight
    }

    private func calculatePortraitCanvasFromOtherSize(
        _ savedNoteData: NoteData,
        currentCanvasEstimatedHeight: CGFloat,
        documentPageSize: CGSize
    ) async -> NoteData {
        let currentCanvasAspectRatio = currentCanvasEstimatedHeight / UIScreen.main.portraitWidth

        switch currentCanvasAspectRatio {
            case _ where currentCanvasAspectRatio > documentPageSize.aspectRatio:
                await calculatePortraitCanvasGreaterAspectRatio(
                    documentAspectRatio: documentPageSize.aspectRatio,
                    currentCanvasEstimatedHeight: currentCanvasEstimatedHeight,
                    documentPageSize: documentPageSize
                )

            case _ where currentCanvasAspectRatio < documentPageSize.aspectRatio:
                await calculatePortraitCanvasLowerAspectRatio(
                    documentAspectRatio: documentPageSize.aspectRatio,
                    currentCanvasEstimatedHeight: currentCanvasEstimatedHeight,
                    documentPageSize: documentPageSize
                )

            default:
                await calculatePortraitCanvasSameAspectRatio(
                    documentPageSize: documentPageSize
                )
        }

        return await scaleCanvasIfNeeded(
            savedNoteData,
            canvasSize: .init(width: canvasPageWidth,
                              height: canvasPageHeight),
            scaleFactor: canvasPageHeight / documentPageSize.height
        )
    }

    private func calculatePortraitCanvasGreaterAspectRatio(
        documentAspectRatio: CGFloat,
        currentCanvasEstimatedHeight: CGFloat,
        documentPageSize: CGSize
    ) async {
        // Update canvas width value
        canvasPageWidth = UIScreen.main.portraitWidth
        // Add vertical space to canvas for fix aspectRatio
        canvasPageHeight = (UIScreen.main.portraitWidth * documentAspectRatio)

        canvasVerticalSpacing = currentCanvasEstimatedHeight - canvasPageHeight
        if (canvasVerticalSpacing ?? 0) < 1 {
            // Discard decimal spacing when have values like '0.492'
            canvasVerticalSpacing = .zero
            canvasPageHeight = currentCanvasEstimatedHeight
        }
    }

    private func calculatePortraitCanvasLowerAspectRatio(
        documentAspectRatio: CGFloat,
        currentCanvasEstimatedHeight: CGFloat,
        documentPageSize: CGSize
    ) async {
        // Calculate current document width using 'currentCanvasEstimatedHeight' and original document aspectRatio
        var calculatedDocumentWidth = currentCanvasEstimatedHeight / documentAspectRatio

        // Add horizontal space to canvas for fix aspectRatio
        canvasHorizontalSpacing = UIScreen.main.portraitWidth - calculatedDocumentWidth
        if (canvasHorizontalSpacing ?? 0) < 1 {
            // Discard decimal spacing when have values like '0.492'
            calculatedDocumentWidth = UIScreen.main.portraitWidth
            canvasHorizontalSpacing = .zero
        }

        // Update canvas width value
        canvasPageWidth = calculatedDocumentWidth
        canvasPageHeight = currentCanvasEstimatedHeight
    }

    private func calculatePortraitCanvasSameAspectRatio(
        documentPageSize: CGSize
    ) async {
        // Update canvas width
        canvasPageWidth = UIScreen.main.portraitWidth
        canvasPageHeight = canvasPageWidth * documentPageSize.aspectRatio
    }

    private func calculateCanvasLandscapeSize(_ noteData: NoteData) async -> CGSize {
        let documentPortraitCanvasSize = noteData.canvasSize
        let documentAspectRatio = documentPortraitCanvasSize.aspectRatio

        // Calculate landscape total page height with portrait height because in landscape it's the width.
        let landscapePageHeight = UIScreen.main.portraitHeight * documentAspectRatio
        let linesVisiblesHeight = calculateLinesVisiblesHeight(for: landscapePageHeight)

        // Landscape Page sizes
        var landscapeHeight = landscapePageHeight
        var landscapeWidth = UIScreen.main.portraitHeight

        if visibleCanvasPageHeight < linesVisiblesHeight {
            let landscapeVisiblesLinesCount = calculateLandscapeVisiblesLinesCount(for: landscapePageHeight)
            let extraLineHeight = (linesVisiblesHeight - visibleCanvasPageHeight) / landscapeVisiblesLinesCount
            landscapeHeight = landscapeHeight - (extraLineHeight * CGFloat(lineConfiguration.lines))
            landscapeWidth = landscapeHeight / documentAspectRatio
        }

        calculateCanvasLandscapeSpacing(
            landscapeWidth: landscapeWidth,
            linesVisiblesHeight: linesVisiblesHeight
        )

        // Return new Canvas size
        return CGSize(width: landscapeWidth,
                      height: landscapeHeight)
    }

    func calculateLinesVisiblesHeight(for landscapeCanvasHeight: CGFloat) -> CGFloat {
        // Calculate landscape line height for new landscape page height
        let landscapeLineHeight = lineHeight(for: landscapeCanvasHeight)
        // Calculate visible landscape lines rounded to near Int
        let landscapeVisiblesLinesCount = calculateLandscapeVisiblesLinesCount(for: landscapeCanvasHeight)
        // Calculate total visible landscape lines height
        return landscapeVisiblesLinesCount * landscapeLineHeight
    }

    private func calculateLandscapeVisiblesLinesCount(for landscapeCanvasHeight: CGFloat) -> CGFloat {
        // Calculate landscape line height for new landscape page height
        let landscapeLineHeight = lineHeight(for: landscapeCanvasHeight)
        // Calculate visible landscape lines rounded to near Int
        return CGFloat(round(visibleCanvasPageHeight / landscapeLineHeight))
    }

    // MARK: - Scale Canvas methods -
    private func scaleCanvasFromLandscapeToPortrait(_ noteData: NoteData) async -> NoteData {
        await scaleCanvasNoteData(
            noteData,
            canvasSize: noteData.canvasSize,
            scaleFactor: noteData.portraitFromLandscapeScaleFactor,
            deviceOrientation: .portrait
        )
    }

    private func scaleCanvasFromPortraitToLandscape(_ noteData: NoteData, landscapeCanvasSize: CGSize) async -> NoteData {
        await scaleCanvasNoteData(
            noteData,
            canvasSize: landscapeCanvasSize,
            scaleFactor: noteData.landscapeFromPortraiScaleFactor,
            deviceOrientation: .landscape
        )
    }

    private func scaleCanvasIfNeeded(
        _ noteData: NoteData,
        canvasSize: CGSize,
        scaleFactor: CGFloat
    ) async -> NoteData {
        guard scaleFactor != 1 else { return noteData }
        return await scaleCanvasNoteData(
            noteData,
            canvasSize: canvasSize,
            scaleFactor: scaleFactor
        )
    }

    private func scaleCanvasNoteData(
        _ savedNoteData: NoteData,
        canvasSize: CGSize,
        scaleFactor: CGFloat,
        deviceOrientation: SimpleOrientation = .portrait
    ) async -> NoteData {
        // Scale canvas drawing data
        let scaledCanvases = scaledCanvases(
            savedNoteData,
            scaleFactor: scaleFactor
        )

        // Scale splits position
        let scaledSplits = scaledSplitsData(
            savedNoteData.splits,
            scaleFactor: scaleFactor
        )

        var scaledNoteData = savedNoteData
        scaledNoteData.canvases = scaledCanvases
        scaledNoteData.splits = scaledSplits

        switch deviceOrientation {
            case .landscape:
                scaledNoteData.canvasLandscapeSize = canvasSize
                scaledNoteData.canvasLandscapeLinesNumber = lineConfiguration.lines
                scaledNoteData.canvasOrientation = .landscape

            case .portrait:
                scaledNoteData.canvasSize = canvasSize
                scaledNoteData.canvasOrientation = .portrait
        }
        scaledNoteData.deviceSize = UIScreen.main.portraitSize
        scaledNoteData.modificationDate = .now

        return scaledNoteData
    }

    private func scaledCanvases(_ noteData: NoteData, scaleFactor: CGFloat) -> [CanvasData] {
        noteData.canvases.map {
            scaledCanvas(
                $0,
                scaleFactor: scaleFactor
            )
        }
    }

    public func scaledCanvas(_ originalCanvas: CanvasData, scaleFactor: CGFloat) -> CanvasData {
        if let drawing = (try? PKDrawing(data: originalCanvas.data)) {
            // drawing
            let canvasTransform = CGAffineTransformScale(
                .identity,
                scaleFactor,
                scaleFactor
            )

            let scaledDrawingData = drawing.transformed(using: canvasTransform).dataRepresentation()
                        
            return .init(
                id: originalCanvas.id,
                data: scaledDrawingData,
                image: originalCanvas.image
            )
        } else {
            return originalCanvas
        }
    }

    private func scaledSplitsData(_ originalSplitsData: SplitData, scaleFactor: CGFloat) -> SplitData {
        var scaledFinishSplit = originalSplitsData.finishSplit
        if let finishSplit = originalSplitsData.finishSplit {
            scaledFinishSplit?.positionX = finishSplit.positionX * scaleFactor
            if let positionY = finishSplit.positionY {
                scaledFinishSplit?.positionY = positionY * scaleFactor
            }
            scaledFinishSplit?.lastUpdate = .now
        }

        let scaledSplits = originalSplitsData.noteSplits.map {
            var scaledSplit = $0
            scaledSplit.positionX = $0.positionX * scaleFactor
            if let positionY = $0.positionY {
                scaledSplit.positionY = positionY * scaleFactor
            }
            scaledSplit.lastUpdate = .now
            return scaledSplit
        }

        var scaledSplitsData = originalSplitsData
        scaledSplitsData.finishSplit = scaledFinishSplit
        scaledSplitsData.noteSplits = scaledSplits
        scaledSplitsData.lastUpdate = .now

        return scaledSplitsData
    }
}
