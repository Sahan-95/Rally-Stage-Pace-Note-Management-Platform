// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct HeaderToolbarNView: View {
    // MARK: - View objects
    @ObservedObject var canvasState: CanvasState
    @ObservedObject var notesState: NotesState

    // MARK: - Public properties
    var tools: [any ToolbarItem]
    var stageInfoNum: String
    var stageInfoName: String
    @Binding var stageInfoDistance: String
    var leadingColumnWidth: CGFloat
    var middleColumnWidth: CGFloat
    var modeColumnWidth: CGFloat
    var settingsColumnWidth: CGFloat
    var groupSpacing: CGFloat
    var horizontalPadding: CGFloat
    var onToolAction: ((CanvasTool?, any ToolbarItem) -> ())?

    // MARK: - Private properties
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
        tools.compactMap { $0 as? CanvasTool }
    }

    private var toolbarActions: [ToolbarAction] {
        tools.compactMap { $0 as? ToolbarAction }
    }

    private var leadingCanvasTools: [CanvasTool] {
        Array(canvasTools.prefix(3))
    }

    private var middleCanvasTools: [CanvasTool] {
        Array(canvasTools.dropFirst(3))
    }

    private var undoRedoActions: [ToolbarAction] {
        toolbarActions.filter { $0.type == .undo || $0.type == .redo }
    }

    private var managePagesAction: ToolbarAction? {
        toolbarActions.first(where: { $0.type == .managePages })
    }

    // MARK: - View body
    var body: some View {
        VStack(alignment: .center) {
            HStack(alignment: .center, spacing: groupSpacing) {
                canvasToolGroupView(leadingCanvasTools)
                    .frame(width: leadingColumnWidth, alignment: .leading)

                canvasToolGroupView(middleCanvasTools)
                    .frame(width: middleColumnWidth, alignment: .leading)

                toolbarActionGroupView(undoRedoActions)
                    .frame(width: modeColumnWidth, alignment: .leading)

                managePagesView
                    .frame(width: settingsColumnWidth)

                rightSideView
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, .padding)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
        .background(Color.grayDark)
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

    // MARK: - Private views
    private func canvasToolGroupView(_ groupedTools: [CanvasTool]) -> some View {
        HStack(alignment: .center, spacing: groupSpacing) {
            ForEach(groupedTools, id: \.id) { canvasTool in
                canvasToolButton(canvasTool)
                    .zIndex(canvasTool.type == .eraserDropdownTool ? 999 : 0)
            }
        }
    }

    private func toolbarActionGroupView(_ actions: [ToolbarAction]) -> some View {
        HStack(alignment: .center, spacing: groupSpacing) {
            ForEach(actions, id: \.id) { toolbarAction in
                toolbarButton(toolbarAction)
            }
        }
    }

    @ViewBuilder
    private var managePagesView: some View {
        if let managePagesAction {
            toolbarButton(managePagesAction)
        } else {
            Color.clear
                .frame(maxHeight: fixedWindowSize.proportionalHeight(with: .toolbarButtonSize))
        }
    }
    
    private var rightSideView: some View {
        StageTitlePageView(
            currentStage: stageInfoNum,
            name: stageInfoName,
            description: $stageInfoDistance
        )
    }

    @ViewBuilder
    private func canvasToolButton(_ canvasTool: CanvasTool) -> some View {
        switch canvasTool.type {

        case .iconoDropdownTool:
            IconoDropdownToolButton(
                tool: canvasTool,
                activeDropdownToolId: $activeDropdownToolId
            ) { selectedTool in
                onToolAction?(canvasState.currentTool, selectedTool)
            } onIconSelected: { iconoItem in
                if let image = UIImage(named: iconoItem.assetName) {
                    // Post notification to directly insert icon into the visible canvas
                    let payload: [String: Any] = ["image": image, "assetName": iconoItem.assetName]
                    NotificationCenter.default.post(
                        name: Notification.notificationInsertIconStamp,
                        object: payload
                    )
                }
            }

        case .changeColorTool:
            ChangeColorToolButton(
                tool: canvasTool,
                isActive: canvasState.recolorColor != nil,
                activeDropdownToolId: $activeDropdownToolId
            ) { updatedTool in
                canvasState.updateCurrentTool(updatedTool)
                onToolAction?(canvasState.currentTool, updatedTool)
            }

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
            ) { selectedTool in
                canvasState.updateCurrentTool(selectedTool)
                onToolAction?(canvasState.currentTool, selectedTool)
            }
        }
    }
    
    @ViewBuilder
    private func toolbarButton(_ toolbarAction: ToolbarAction) -> some View {
        switch toolbarAction.type {
        case .undo:
            ToolbarUndoActionButton(
                toolAction: toolbarAction,
                isEnabled: notesState.isUndoEnabled
            ) { action in
                onToolAction?(canvasState.currentTool, action)
            }

        case .redo:
            ToolbarUndoActionButton(
                toolAction: toolbarAction,
                isEnabled: notesState.isRedoEnabled
            ) { action in
                onToolAction?(canvasState.currentTool, action)
            }

        default:
            ToolbarActionButton(toolAction: toolbarAction) { action in
                onToolAction?(canvasState.currentTool, action)
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let padding: CGFloat = 8
    static let toolbarButtonSize: CGFloat = 94
}

struct HeaderToolbarNView_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            HeaderToolbarNView(
                canvasState: canvasState,
                notesState: notesState,
                tools: tools,
                stageInfoNum: "1",
                stageInfoName: "La Bollène-Vésubie",
                stageInfoDistance: .constant("15.245 km"),
                leadingColumnWidth: proxy.size.proportionalWidth(with: 298),
                middleColumnWidth: proxy.size.proportionalWidth(with: 298),
                modeColumnWidth: proxy.size.proportionalWidth(with: 196),
                settingsColumnWidth: proxy.size.proportionalWidth(with: 94),
                groupSpacing: .padding,
                horizontalPadding: .padding
            ) { _, _ in }
            .frame(height: proxy.size.proportionalHeight(with: 136))
        }
    }
}
