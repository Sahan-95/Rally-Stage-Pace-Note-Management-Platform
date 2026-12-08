// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit

// MARK: - CanvasState Canvas Tools Extension -
extension CanvasState {
    func updateMagicButtonTool(_ tool: CanvasTool?) {
        onShowDropDown(nil)
        guard let tool else {
            restoreToCurrentTool()
            return
        }

        if currentMagicTool?.id == tool.id {
            restoreToCurrentTool()
        } else {
            currentMagicTool = tool
            if tool.type == .splitTime {
                updateCurrentTool(tool)
            }
        }
    }

    func updateCurrentTool(_ selectedTool: CanvasTool) {
        switch selectedTool.type {
            case .splitTime:
                isAddSplitTapped = true

        case .changeColorTool:
                currentTool = selectedTool
                if let inkTool = selectedTool.tool as? PKInkingTool {
                    recolorColor = inkTool.color
                }

        case .inkingTool, .inkingCorrectorTool, .eraserTool, .lassoTool, .vectorEraserTool , .colorTool, .iconoDropdownTool, .eraserDropdownTool:
                recolorColor = nil
                var tool = selectedTool
                if tool.type == .eraserTool || tool.type == .vectorEraserTool || tool.type == .eraserDropdownTool {
                    tool.updateSelectedSizeValue(tool.indexSizeSelectedValue)
                }
                currentTool = tool

            case .lineWidthTool:
                currentTool.updateSelectedSizeValue(selectedTool.indexSizeSelectedValue)
        }
    }

    func updatePageConfiguration(notesMode: NoteModeType) {
        updateLinesCofigurations(with: noteSettings?.pageSettings,
                                 mode: notesMode)

        if let notesLineConfiguration = notesLineConfiguration {
            // Line configuration
            lineConfiguration = notesLineConfiguration
        }

        // Page counter position
        pageCounterPosition = pageCounterAlignmentSettings.alignment

        // Page counter direction
        pageCounterDirection = pageCounterTypeSettings

        updateCanvasPageOffset(0)

        Task { [weak self] in
            // Update current page and tools
            await self?.prepareCanvasScale()

            self?.updateCanvasPage(self?.currentPage)
            self?.updateCanvasPageOffset(self?.currentPage)
            self?.updateMagicToolAndCurrentTool()
        }
    }

    func isDisabled(_ tool: CanvasTool) -> Bool {
        tool.type == .lineWidthTool && !(currentTool.tool is PKInkingTool)
    }

    func needShowToolDropdownOnTap(_ tool: CanvasTool) -> Bool {
        tool.type == .lineWidthTool
    }

    func restoreToCurrentTool() {
        currentMagicTool = nil
        isAddSplitTapped = false
    }
}
