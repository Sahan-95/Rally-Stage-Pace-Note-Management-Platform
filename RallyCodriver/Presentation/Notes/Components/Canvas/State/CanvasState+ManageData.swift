// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit

// MARK: - CanvasState Manage Data Extension -
extension CanvasState {
    func getUpdatedNoteData() -> NoteData {
        NoteData(
            canvases: getDataOfDrawings(),
            splits: .init(
                version: Versions.splits,
                noteSplits: splits,
                finishSplit: finishSplit
            ),
            lastShownPage: currentPage,
            canvasSize: delegate?.document.noteData?.canvasSize ?? .init(width: UIScreen.main.portraitWidth,
                                                                         height: estimatedCanvasHeight),
            canvasLandscapeSize: delegate?.document.noteData?.canvasLandscapeSize,
            canvasOrientation: (documentHasImages() == true) ? .portrait : settingsOrientation,
            deviceSize: UIScreen.main.portraitSize,
            hasImages: documentHasImages()
        )
    }

    func updateLinesCofigurations(with pageSettings: PageSettings?, mode noteMode: NoteModeType) {
        guard let pageSettings else { return }

        let noteLinesConfiguration = NoteLinesConfiguration(
            lines: settings?.pageLines ?? Constants.settingsDefaultLines,
            lineWidth: pageSettings.lineWidth,
            lineColor: pageSettings.lineColor,
            selectedLine: noteMode == .N || noteMode == .P ? nil : pageSettings.readingLine,
            selectedColor: noteMode == .N || noteMode == .P ? Color.clear : pageSettings.readingLineColor,
            pageBackgroundColor: pageSettings.backgroundColor,
            isGridActive: pageSettings.isGridActive,
            gridColor: pageSettings.gridColor,
            gridWidth: pageSettings.gridWidth
        )

        switch noteMode {
            case .N:
                lineConfigurationN = noteLinesConfiguration

            case .R:
                lineConfigurationR = noteLinesConfiguration
            
            case .P:
                lineConfigurationR = noteLinesConfiguration
        }
    }
    
    func createInitialCanvases() {
        canvasPageWidth = UIScreen.main.portraitWidth

        canvases.removeAll()
        splits.removeAll()

        canvases = [
            getNewPage()
        ]

        updateCanvasPage(canvases.first?.id ?? .init())
        updateCanvasPageOffset(pageOffset(for: currentPage ?? .init()))
    }
    
    func parseCanvasesData(from noteData: NoteData) {
        canvases.removeAll()
        splits.removeAll()

        // CAMBIAR ESCALA DOCUMENTOS
        
        canvases = noteData.canvases.map { canvasData in
            .init(
                id: canvasData.id,
                //canvasRendition: (try? PKDrawing(data: scaledCanvas(canvasData, scaleFactor: 1.1).data)) ?? PKDrawing(),
                canvasRendition: (try? PKDrawing(data: canvasData.data)) ?? PKDrawing(),
                canvasImage: canvasData.image ?? Data(),
                iconStamps: canvasData.iconStamps ?? [],
                splitActions: .init(
                    removeSplit: self.removeSplit(id:),
                    addSplit: self.addSplit(pageId:touchPoint:),
                    moveSplit: self.moveSplit(split:pageId:touchPoint:),
                    isAddSplitTapped: { self.isAddSplitTapped }
                )
            )
        }

        updateSplitsData(from: noteData)
        
        if (goFirstPage) {
            updateCanvasPage(canvases.first?.id ?? .init())
        }
        else {
            updateCanvasPage(noteData.lastShownPage ?? canvases.first?.id ?? .init())
        }
        
        updateCanvasPageOffset(pageOffset(for: currentPage ?? .init()))
    }

    func updateCanvasesPages(with updatedCanvases: [CanvasViewData], for selectedPage: UUID) {
        currentPage = selectedPage
        
        updateSplits(for: updatedCanvases)
        canvases = updatedCanvases
        
        pageGoTo = selectedPage
        updateCanvasPageOffset(pageOffset(for: selectedPage))
    }

    func updateMagicToolAndCurrentTool() {
        if let currentMagicTool, let noteSettings {
            self.currentMagicTool = noteSettings.magicButtonsSettings.first {
                $0?.id == currentMagicTool.id
            } ?? nil
        } else {
            currentMagicTool = nil
        }

        // Prefer any tool explicitly marked active in settings
        // This is set by markActiveToolInSettings() before navigating to settings
        if let activeTool = noteSettings?.toolsSettings.first(where: { ($0 as? CanvasTool)?.isActive ?? false }) as? CanvasTool {
            var restored = activeTool
            // Ensure the PKTool width matches the selected size index after decoding from settings
            restored.updateSelectedSizeValue(restored.indexSizeSelectedValue)
            updateCurrentTool(restored)
            return
        }

        // If no tool is marked active, but we previously had a currentTool with the same id
        // ensure the user's previously selected tool remains active and is restored.
        let previousId = self.currentTool.id
        if let matching = noteSettings?.toolsSettings.first(where: { ($0 as? CanvasTool)?.id == previousId }) as? CanvasTool {
            var restored = matching
            if !restored.isActive {
                restored.toogleIsActive()
            }
            // Ensure the PKTool width matches the selected size index after decoding from settings
            restored.updateSelectedSizeValue(restored.indexSizeSelectedValue)
            updateCurrentTool(restored)
            return
        }

        // Fallback: select the first available canvas tool
        if let fallback = noteSettings?.toolsSettings.first(where: { $0 is CanvasTool }) as? CanvasTool {
            updateCurrentTool(fallback)
        }
    }
    
    func documentHasImages() -> Bool {
        for canva in canvases { if !canva.canvasImage.isEmpty { return true } }
        return false
    }

    @discardableResult
    func saveDataAndUpdate() async -> DocumentData? {
        await delegate?.saveDataAndUpdate(with: getUpdatedNoteData())
    }

    func saveData() async {
        await delegate?.saveData(with: getUpdatedNoteData())
    }

    private func getDataOfDrawings() -> [CanvasData] {
        canvases.map {
            .init(id: $0.id,
                  data: $0.canvasRendition.dataRepresentation(),
                  image: $0.canvasImage,
                  iconStamps: $0.iconStamps.isEmpty ? nil : $0.iconStamps)
        }
    }
}
