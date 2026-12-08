// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import PencilKit
import Combine


protocol GetCanvasToolsUseCaseProtocol {
    var toolbarItems: AnyPublisher<[ToolbarAction], Never> { get }
    var canvasToolItems: AnyPublisher<[any ToolbarItem], Never> { get }

    func fetch(for noteMode: NoteModeType, from settings: SettingsData?)
    func manageActionPressed(_ tool: any ToolbarItem, currentTool: CanvasTool?)
    func updateTool(type: ToolbarActionType, isActive: Bool) -> ToolbarAction?
}

class GetCanvasToolsUseCase: GetCanvasToolsUseCaseProtocol {
    // MARK: - Dependencies Injection
    @Injected private var getNotebookSettingsUseCase: GetNotebookSettingsUseCaseProtocol
    @Injected private var getHeaderToolbarItemsUseCase: GetHeaderToolbarItemsUseCaseProtocol

    // MARK: - Public properties
    var toolbarItems: AnyPublisher<[ToolbarAction], Never> {
        toolbarActions.eraseToAnyPublisher()
    }
    var canvasToolItems: AnyPublisher<[any ToolbarItem], Never> {
        canvasTools.eraseToAnyPublisher()
    }

    // MARK: - Private properties
    private var canvasTools = CurrentValueSubject<[any ToolbarItem], Never>([])
    private var toolbarActions = CurrentValueSubject<[ToolbarAction], Never>([])


    // MARK: - Public functions
    func fetch(for noteMode: NoteModeType, from settings: SettingsData?) {
        let canvasSettings = settings ?? getNotebookSettingsUseCase.originalSettings
        
        // Merge saved tools with default tools to ensure new tools are included
        let mergedToolsSettings = mergeToolsSettings(canvasSettings, for: noteMode)
        
        let headerCanvasToolbarActionItems = getHeaderToolbarItemsUseCase.headerCanvasToolbarActionItems(for: noteMode)
        switch noteMode {
            case .N:
                canvasTools.send(mergedToolsSettings + headerCanvasToolbarActionItems)

            case .R:
                canvasTools.send(mergedToolsSettings + headerCanvasToolbarActionItems)
            
            case .P:
                canvasTools.send(mergedToolsSettings + headerCanvasToolbarActionItems)
        }

        toolbarActions.send(getHeaderToolbarItemsUseCase.headerToolbarItems(for: noteMode))
    }

    func manageActionPressed(_ tool: any ToolbarItem, currentTool: CanvasTool? = nil) {
        switch tool {
            case let canvasTool as CanvasTool:
                manageCanvasToolAction(canvasTool, currentTool)
                canvasTools.send(canvasTools.value)

            case let toolbarAction as ToolbarAction:
                manageToolbarAction(toolbarAction)
                toolbarActions.send(toolbarActions.value)

            default: break
        }
    }

    func updateTool(type: ToolbarActionType, isActive: Bool) -> ToolbarAction? {
        if let toolbarAction = toolbarActions.value.first(where: { $0.type == type }),
           toolbarAction.isActive != isActive {
            let updated = manageToolbarAction(toolbarAction)
            toolbarActions.send(toolbarActions.value)
            return updated
        } else {
            return nil
        }
    }

    // MARK: - Private functions
    private func manageCanvasToolAction(_ toolAction: CanvasTool,
                                        _ canvasCurrentTool: CanvasTool?) {
        switch toolAction.type {
            case .lineWidthTool:
                manageLineWidthAction(canvasToolUpdated: toolAction,
                                      canvasCurrentTool)

            case .splitTime:
                break

            default:
                manageCanvasToolAction(toolAction)
        }
    }

    private func manageCanvasToolAction(_ canvasToolUpdated: CanvasTool) {
        let canvasToolsUpdated = canvasTools
        for index in 0..<canvasToolsUpdated.value.count {
            switch canvasToolsUpdated.value[index] {
                case var item as CanvasTool:
                    if item.id == canvasToolUpdated.id {
                        // If it's tool updated an isn't active activated tool
                        item = canvasToolUpdated
                        if !item.isActive {
                            item.toogleIsActive()
                        }
                        canvasToolsUpdated.value[index] = item
                    } else if item.type == .lineWidthTool {
                        // If it's line width selector update current selection size for tool
                        item.updateSelectedSizeValue(canvasToolUpdated.indexSizeSelectedValue)
                        canvasToolsUpdated.value[index] = item
                    } else if item.isActive {
                        // Else toogle is active property
                        item.toogleIsActive()
                        canvasToolsUpdated.value[index] = item
                    }

                default: break
            }
        }

        canvasTools = canvasToolsUpdated
        
        // When a canvas tool is selected, deactivate any active selectable toolbar actions (like magic button)
        deactivateSelectableToolbarActions()
    }

    private func manageLineWidthAction(canvasToolUpdated: CanvasTool,
                                       _ canvasCurrentTool: CanvasTool?) {
        for index in 0..<canvasTools.value.count {
            switch canvasTools.value[index] {
                case var canvasTool as CanvasTool:
                    if canvasTool.id == canvasCurrentTool?.id && canvasTool.tool is PKInkingTool {
                        // Update current PKInkingTool with selected line size
                        canvasTool.updateSelectedSizeValue(canvasToolUpdated.indexSizeSelectedValue)
                        canvasTools.value[index] = canvasTool
                    } else if canvasTool.type == .lineWidthTool {
                        // Update lineWidthTool with new selected line size
                        canvasTools.value[index] = canvasToolUpdated
                    }

                default: break
            }
        }
    }

    @discardableResult
    private func manageToolbarAction(_ toolbarPressedAction: ToolbarAction) -> ToolbarAction {
        var toolbarPressed = toolbarPressedAction
        
        // Only toggle if the action is selectable and we're activating it (not deactivating)
        if toolbarPressed.isSelectable {
            // If activating a selectable toolbar action, deactivate all canvas tools
            // Exception: magicButtons operates independently and coexists with drawing tools
            if !toolbarPressed.isActive && toolbarPressed.type != .magicButtons {
                deactivateAllCanvasTools()
            }
            toolbarPressed.toogleIsActive()
        }

        updateToolbarAction(toolbarPressed)
        return toolbarPressed
    }
    
    /// Deactivates all active canvas tools to ensure mutual exclusivity with toolbar actions
    private func deactivateAllCanvasTools() {
        for index in 0..<canvasTools.value.count {
            switch canvasTools.value[index] {
                case var item as CanvasTool where item.isActive && item.type != .lineWidthTool:
                    item.toogleIsActive()
                    canvasTools.value[index] = item
                    
                default: break
            }
        }
    }
    
    /// Deactivates selectable toolbar actions (excluding GPS and magicButtons which are independent)
    /// GPS should only be toggled when explicitly clicked by the user
    /// magicButtons operates as an independent toggle and coexists with drawing tools
    /// Used when a canvas tool is selected to ensure mutual exclusivity
    private func deactivateSelectableToolbarActions() {
        for index in 0..<toolbarActions.value.count {
            // Exclude GPS and magicButtons from auto-deactivation - they operate independently
            if toolbarActions.value[index].isSelectable &&
               toolbarActions.value[index].isActive &&
               toolbarActions.value[index].type != .gps &&
               toolbarActions.value[index].type != .magicButtons {
                toolbarActions.value[index].toogleIsActive()
            }
        }
    }

    private func updateToolbarAction(_ toolbarPressedAction: ToolbarAction) {
        for index in 0..<toolbarActions.value.count {
            if toolbarActions.value[index].id == toolbarPressedAction.id {
                toolbarActions.value[index] = toolbarPressedAction
            }
        }
    }
    
    // MARK: - Private functions
    
    /// Merges saved tools settings with default tools settings to ensure new tools
    /// from app updates are included while preserving user customizations.
    /// This is called when loading a document to migration old documents with new tools.
    private func mergeToolsSettings(_ settings: SettingsData, for noteMode: NoteModeType) -> [any ToolbarItem] {
        let defaultTools: [any ToolbarItem]
        
        switch noteMode {
            case .N:
                defaultTools = getNotebookSettingsUseCase.originalSettings.modeN.toolsSettings
            case .R:
                defaultTools = getNotebookSettingsUseCase.originalSettings.modeR.toolsSettings
            case .P:
                defaultTools = getNotebookSettingsUseCase.originalSettings.modeP.toolsSettings
        }
        
        // Get saved tools from the document
        let savedTools: [any ToolbarItem]
        switch noteMode {
            case .N:
                savedTools = settings.modeN.toolsSettings
            case .R:
                savedTools = settings.modeR.toolsSettings
            case .P:
                savedTools = settings.modeP.toolsSettings
        }
        
        // Merge: Use saved tools if they exist, otherwise use defaults
        // This ensures new tools from app updates are added while preserving user choices
        return mergeToolbarItems(savedTools, with: defaultTools)
    }
    
    /// Merges two arrays of toolbar items, preferring saved items but adding any new default items.
    /// This ensures backward compatibility when new tools are added in app updates.
    private func mergeToolbarItems(_ savedTools: [any ToolbarItem], with defaultTools: [any ToolbarItem]) -> [any ToolbarItem] {
        guard !savedTools.isEmpty else { return defaultTools }
        
        // Build the merged list: start with saved tools, then add any missing default tools
        var mergedTools = savedTools
        
        // Check each default tool to see if it's already in saved tools
        for defaultTool in defaultTools {
            let isToolInSaved = savedTools.contains { savedTool in
                // Compare by type and id if available
                if let savedCanvasTool = savedTool as? CanvasTool,
                   let defaultCanvasTool = defaultTool as? CanvasTool {
                    return savedCanvasTool.type == defaultCanvasTool.type
                }
                if let savedToolbarAction = savedTool as? ToolbarAction,
                   let defaultToolbarAction = defaultTool as? ToolbarAction {
                    return savedToolbarAction.type == defaultToolbarAction.type
                }
                return false
            }
            
            if !isToolInSaved {
                mergedTools.append(defaultTool)
            }
        }
        
        return mergedTools
    }
}
