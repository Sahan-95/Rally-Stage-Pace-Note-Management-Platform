// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct EraserDropdownToolButton: View {
    // MARK: - Public properties
    let tool: CanvasTool
    /// Optional override to consider the tool active even if its internal `isActive` flag is not set.
    /// Used to keep the header UI in sync with the `CanvasState.currentTool` after returning from settings.
    var isActiveOverride: Bool = false
    @Binding var activeDropdownToolId: String?
    /// The eraser type configured in settings (pixel or stroke/vector).
    /// Passed through to EraserDropdownView so re-selecting the eraser sub-tool
    /// respects the user's saved eraser type preference.
    var toolEraserType: ToolEraserType = .pixel
    let onToolSelected: (CanvasTool) -> Void

    // MARK: - Private state
    @State private var showDropdown: Bool = false          // ← local state, same pattern as IconoDropdownToolButton
    @State private var lastSelectedSubTool: EraserSubToolType = .inkingCorrector
    @State private var orientation = UIDevice.current.orientation

    // MARK: - Sub-tool definition
    enum EraserSubToolType {
        case inkingCorrector
        case pixelEraser
    }

    // MARK: - Derived properties
    /// Determines which eraser sub-tool type is currently active by inspecting the PKTool stored in the CanvasTool.
    /// - If it's a PKInkingTool, we're using the Inker Corrector.
    /// - If it's a PKEraserTool, we're using the Pixel/Trazo Eraser.
    private var currentSubToolType: EraserSubToolType {
        if tool.tool is PKInkingTool {
            return .inkingCorrector
        } else if tool.tool is PKEraserTool {
            return .pixelEraser
        } else {
            // Default to corrector if tool type is unclear
            return .inkingCorrector
        }
    }

    // MARK: - Derived state
    private var backgroundColor: Color {
        let active = showDropdown || isActiveOverride || tool.isActive
        return active ? .colorPrimary : .white
    }

    private var iconColor: Color {
        let active = showDropdown || isActiveOverride || tool.isActive
        return active ? .white : .colorTextTabbar
    }

    // MARK: - Body
    var body: some View {
        Button { } label: {
            iconView
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(
            maxWidth: fixedWindowSize.proportionalWidth(with: .componentSize),
            maxHeight: fixedWindowSize.proportionalHeight(with: .componentSize)
        )
        .detectOrientation($orientation)
        .background(backgroundColor)
        .cornerRadius(.cornerRadius)
         .overlay(alignment: .bottom) {
             if showDropdown {
                 eraserDropdownOverlay
                     .transition(
                         .asymmetric(
                             insertion: .move(edge: .top).combined(with: .opacity),
                             removal: .move(edge: .top).combined(with: .opacity)
                         )
                     )
                     .zIndex(1000)
             }
         }
         // ── Tap gesture — same pattern as IconoDropdownToolButton ──────────
         .simultaneousGesture(
             TapGesture().onEnded {
                 // Sync state to current tool when opening dropdown
                 lastSelectedSubTool = currentSubToolType
                 toggleDropdown()
             }
         )
         .animation(
             .spring(response: 0.28, dampingFraction: 0.72),
             value: showDropdown
         )
         // ── Sync lastSelectedSubTool when tool changes (e.g., returning from settings) ──
         .onAppear {
             lastSelectedSubTool = currentSubToolType
         }
         .onChange(of: tool.id) {
             lastSelectedSubTool = currentSubToolType
         }
         // ── Sync lastSelectedSubTool when the underlying PKTool type changes (e.g., after settings round-trip) ──
         .onChange(of: tool.tool is PKEraserTool) {
             lastSelectedSubTool = currentSubToolType
         }
         // ── Listen for other tools opening — close eraser dropdown ────────
        // Same receiver pattern as IconoDropdownToolButton
        .onReceive(
            NotificationCenter.default.publisher(
                for: Notification.notificationToolDropdown
            )
        ) { notification in
            let openedId = notification.object as? String
            // If another tool opened (different id or nil broadcast), close ours
            if openedId != tool.id {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                    showDropdown = false
                }
            }
        }
    }

    // MARK: - Dropdown overlay
    private var eraserDropdownOverlay: some View {
        GeometryReader { geo in
            EraserDropdownView(
                showDropdown: $showDropdown,
                lastSelectedSubTool: $lastSelectedSubTool,
                tool: tool,
                columnWidth: fixedWindowSize.proportionalWidth(with: .componentSize),
                rowHeight: fixedWindowSize.proportionalHeight(with: .componentSize),
                toolEraserType: toolEraserType
            ) { selectedTool in

                onToolSelected(selectedTool)

                withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                    showDropdown = false
                }
                onShowDropDown(nil)
            }
            .padding(.leading, .dropdownLeadingPadding)
            .offset(
                x: 0,
                y: geo.size.height + .dropdownTopPadding
            )
        }
        .frame(
            width: fixedWindowSize.proportionalWidth(with: .componentSize) * 2
                    + .dropdownLeadingPadding
                    + .panelPadding * 2,
            height: fixedWindowSize.proportionalHeight(with: .componentSize)
                    + .panelPadding * 2
        )
    }

    // MARK: - Icon view
    private var iconView: some View {
        VStack {
            currentIcon
                .resizable()
                .renderingMode(.template)
                .foregroundColor(iconColor)
                .aspectRatio(1, contentMode: .fit)
                .frame(
                    maxWidth: fixedWindowSize.proportionalWidth(with: .iconSize),
                    maxHeight: fixedWindowSize.proportionalHeight(with: .iconSize)
                )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var currentIcon: Image {
        switch lastSelectedSubTool {
        case .inkingCorrector:
            return .iconNotesCorrector
        case .pixelEraser:
            return .iconPixelTrazoCorrector
        }
    }

    // MARK: - Actions
    private func toggleDropdown() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
            showDropdown.toggle()
            if showDropdown {
                // Broadcast to close ALL other dropdowns (pen, marker, icono, etc.)
                onShowDropDown(tool.id)
            } else {
                onShowDropDown(nil)
            }
        }
    }
}

// MARK: - Private CGFloat constants
private extension CGFloat {
    static let componentSize: CGFloat = 94
    static let iconSize: CGFloat = 50
    static let cornerRadius: CGFloat = 8
    static let dropdownTopPadding: CGFloat = 8
    static let dropdownLeadingPadding: CGFloat = 16
    static let panelPadding: CGFloat = 8
}
