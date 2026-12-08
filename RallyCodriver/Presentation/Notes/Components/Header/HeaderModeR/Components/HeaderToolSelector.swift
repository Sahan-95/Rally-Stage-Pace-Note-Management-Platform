// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct HeaderToolSelector: View {
    // MARK: - View objects
    @ObservedObject var canvasState: CanvasState
    @ObservedObject var notesState: NotesState

    // MARK: - Public properties
    var toolbarItems: [any ToolbarItem]
    var onToolAction: ((CanvasTool?, any ToolbarItem) -> ())?
    
    // MARK: - Private properties
    @State private var showedDropdownToolId: UUID? = nil

    /// The tool.id of whichever inking-preset dropdown is currently open.
    @State private var activeDropdownToolId: String? = nil

    /// Prevents circular notification re-broadcasts.
    /// Set to `true` right before `activeDropdownToolId` is changed inside
    /// `onReceive`; the `onChange` handler checks and resets it so that the
    /// nil value is **not** re-broadcast via `onShowDropDown`.
    @State private var isSyncingDropdownFromNotification = false

    /// IDs of all inking tools (pen, marker) that use the `activeDropdownToolId` binding.
    private var inkingToolIds: Set<String> {
        Set(canvasTools.filter { $0.type == .inkingTool }.map { $0.id })
    }

    private var canvasTools: [CanvasTool] {
        toolbarItems.compactMap { $0 as? CanvasTool }
    }

    // MARK: - View body
    var body: some View {
        VStack {
            canvasToolsView
                .padding(.all, .padding)
                .background(backgroudShape)
                .zIndex(1)
        }
        .onAppear() {
            if let currentTool = toolbarItems.first(where: { $0.isActive } ) as? CanvasTool {
                canvasState.updateCurrentTool(currentTool)
            }
        }
        // ── Bridge: pencil dropdown ↔ NotificationCenter dropdowns ──
        // When the pencil dropdown opens/closes, broadcast to close other dropdowns.
        .onChange(of: activeDropdownToolId) { newId in
            // If this change was triggered by onReceive (closing pencil in
            // response to another dropdown opening), don't re-broadcast —
            // that would create a circular notification that closes the
            // dropdown that just opened.
            if isSyncingDropdownFromNotification {
                isSyncingDropdownFromNotification = false
                return
            }
            onShowDropDown(newId)
        }
        // When another dropdown opens (icono, eraser, change color), close the pencil dropdown.
        .onReceive(
            NotificationCenter.default.publisher(
                for: Notification.notificationToolDropdown
            )
        ) { notification in
            let openedId = notification.object as? String
            // Only react to non-inking dropdowns; inking dropdowns are already
            // managed via activeDropdownToolId and onChange above.
            if let openedId, inkingToolIds.contains(openedId) { return }
            // Prevent circular re-broadcast of the nil value.
            guard !isSyncingDropdownFromNotification else { return }
            if activeDropdownToolId != nil {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                    // Set the flag before changing the id.
                    isSyncingDropdownFromNotification = true
                    activeDropdownToolId = nil
                }
            }
        }
    }
    
    private var backgroudShape: some View {
        Rectangle()
            .fill(Color.grayDark)
            .cornerRadius(.cornerRadius, corners: [.bottomLeft, .bottomRight])
    }
    
    // MARK: - Private views
    private var canvasToolsView: some View {
        HStack {
            ForEach(toolbarItems, id: \.id) { tool in
                switch tool {
                    case let canvasTool as CanvasTool:
                        if canvasTool.type == .inkingTool || canvasTool.type == .eraserDropdownTool {
                            canvasToolButton(canvasTool)
                        }
                        
                    case let toolbarAction as ToolbarAction:
                        if toolbarAction.type == .undo || toolbarAction.type == .redo {
                            toolbarButton(toolbarAction)
                        }
                        
                    default: EmptyView()
                }
            }
            .zIndex(-1)
        }
    }

    private func canvasToolButton(_ canvasTool: CanvasTool) -> some View {
        Group {
            switch canvasTool.type {
            case .eraserDropdownTool:
                            EraserDropdownToolButton(
                                    tool: canvasTool,
                                    isActiveOverride: canvasState.currentTool.id == canvasTool.id,
                                    activeDropdownToolId: $activeDropdownToolId,
                                    toolEraserType: canvasState.noteSettings?.toolEraserType ?? .pixel
                                ) { selectedTool in
                    canvasState.updateCurrentTool(selectedTool)
                    onToolAction?(canvasState.currentTool, selectedTool)
                }
                .zIndex(activeDropdownToolId == canvasTool.id ? 999 : 0)

            default:
                CanvasToolPickerView(
                    canvasState: canvasState,
                    tool: canvasTool,
                    activeDropdownToolId: $activeDropdownToolId
                ) { canvasTool in
                    canvasState.updateCurrentTool(canvasTool)
                    onToolAction?(canvasState.currentTool, canvasTool)
                }
            }
        }
    }
    
    private func toolbarButton(_ toolbarAction: ToolbarAction) -> some View {
        switch toolbarAction.type {
            case .undo:
                ToolbarUndoActionButton(
                    toolAction: toolbarAction,
                    isEnabled: notesState.isUndoEnabled
                ) { toolbarAction in
                    onToolAction?(canvasState.currentTool,
                                  toolbarAction)
                }.asAnyView

            case .redo:
                ToolbarUndoActionButton(
                    toolAction: toolbarAction,
                    isEnabled: notesState.isRedoEnabled
                ) { toolbarAction in
                    onToolAction?(canvasState.currentTool,
                                  toolbarAction)
                }.asAnyView

            default:
                ToolbarActionButton(
                    toolAction: toolbarAction
                ) { toolbarAction in
                    onToolAction?(canvasState.currentTool,
                                  toolbarAction)
                }.asAnyView
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let padding: CGFloat = 8
    static let cornerRadius: CGFloat = 8
}

struct HeaderToolSelector_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            HeaderToolSelector(
                canvasState: canvasState,
                notesState: notesState,
                toolbarItems: tools) { _, _ in
                    
                }
                .frame(height: proxy.size.proportionalHeight(with: 136))
        }
    }
}
