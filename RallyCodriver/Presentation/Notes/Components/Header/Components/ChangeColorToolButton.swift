// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

// MARK: - ChangeColorToolButton
struct ChangeColorToolButton: View {

    // MARK: - Public properties
    var tool: CanvasTool
    var isActive: Bool = false
    @Binding var activeDropdownToolId: String?

    /// Called when the user picks a color.
    var onColorSelected: ((CanvasTool) -> Void)?

    // MARK: - Private state
    @State private var showDropdown: Bool = false
    @State private var selectedOptionId: Int? = nil
    @State private var orientation = UIDevice.current.orientation

    // MARK: - Derived appearance
    private var backgroundColor: Color {
        (showDropdown || isActive) ? .colorPrimary : .white
    }

    private var iconColor: Color {
        (showDropdown || isActive) ? .white : .colorTextTabbar
    }

    // MARK: - View body
    var body: some View {
        Button { } label: {
            iconView
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(
            maxWidth:  fixedWindowSize.proportionalWidth(with: .componentSize),
            maxHeight: fixedWindowSize.proportionalHeight(with: .componentSize)
        )
        .detectOrientation($orientation)
        .background(backgroundColor)
        .cornerRadius(.cornerRadius)
        // ── Dropdown overlay ──────────────────────────────────────────────
        .overlay(alignment: .bottom) {
            if showDropdown {
                colorDropdownOverlay
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal:   .move(edge: .top).combined(with: .opacity)
                        )
                    )
                    .zIndex(100)
            }
        }
        // ── Tap — toggle dropdown ─────────────────────────────────────────
        .simultaneousGesture(
            TapGesture().onEnded {
                toggleDropdown()
            }
        )
        // ── Listen for other tools opening — auto-close ───────────────────
        .onReceive(
            NotificationCenter.default.publisher(
                for: Notification.notificationToolDropdown
            )
        ) { notification in
            let openedId = notification.object as? String
            if openedId != tool.id {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                    showDropdown = false
                }
            }
        }
    }

    // MARK: - Dropdown overlay (GeometryReader + zero-height frame pattern)
    private var colorDropdownOverlay: some View {
        GeometryReader { geo in
            ChangeColorDropdownView(
                options: ColorOption.defaults,
                selectedOptionId: selectedOptionId,
                onSelect: handleColorSelection
            )
            .offset(x: 0, y: geo.size.height + .dropdownTopPadding)
        }
        .frame(
            width:  fixedWindowSize.proportionalWidth(with: .componentSize),
            height: 0
        )
    }

    // MARK: - Icon view
    private var iconView: some View {
        VStack {
            if let icon = tool.icon {
                icon
                    .resizable()
                    .renderingMode(.template)
                    .foregroundColor(iconColor)
                    .aspectRatio(1, contentMode: .fit)
                    .frame(
                        maxWidth:  fixedWindowSize.proportionalWidth(with: .iconSize),
                        maxHeight: fixedWindowSize.proportionalHeight(with: .iconSize)
                    )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Private helpers
    private func toggleDropdown() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
            showDropdown.toggle()
            onShowDropDown(showDropdown ? tool.id : nil)
        }
    }

    private func handleColorSelection(_ option: ColorOption) {
        selectedOptionId = option.id

        var updatedTool = tool
        switch updatedTool.tool {
        case let inkTool as PKInkingTool:
            var mutableInk = inkTool
            mutableInk.color = option.uiColor
            updatedTool = CanvasTool(
                id: tool.id,
                type: tool.type,
                tool: mutableInk,
                values: tool.values,
                sizes: tool.sizes,
                indexSizeSelectedValue: tool.indexSizeSelectedValue,
                isSelectable: tool.isSelectable
            )
        default:
            // Fallback: create a pen tool with the selected color
            let fallbackInk = PKInkingTool(.pen, color: option.uiColor, width: Constants.pencilMinSize)
            updatedTool = CanvasTool(
                id: tool.id,
                type: tool.type,
                tool: fallbackInk,
                values: tool.values,
                sizes: tool.sizes,
                indexSizeSelectedValue: tool.indexSizeSelectedValue,
                isSelectable: tool.isSelectable
            )
        }

        withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
            showDropdown = false
        }
        onShowDropDown(nil)
        onColorSelected?(updatedTool)
    }
}

// MARK: - Private CGFloat constants
private extension CGFloat {
    static let componentSize:      CGFloat = 94
    static let iconSize:           CGFloat = 50
    static let cornerRadius:       CGFloat = 8
    static let dropdownTopPadding: CGFloat = 8
}

