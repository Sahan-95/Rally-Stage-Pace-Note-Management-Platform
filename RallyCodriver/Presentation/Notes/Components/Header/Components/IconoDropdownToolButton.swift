// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct IconoDropdownToolButton: View {

    // MARK: - Public properties
    var tool: CanvasTool
    @Binding var activeDropdownToolId: String?
    var toolSelected: ((CanvasTool) -> Void)?
    var onIconSelected: ((IconoItem) -> Void)?

    // MARK: - Private properties
    @State private var orientation = UIDevice.current.orientation
    // ← KEY FIX: use local state instead of writing to activeDropdownToolId
    // This avoids interfering with CanvasToolPickerView's pencil dropdown logic
    @State private var showDropdown: Bool = false

    private var backgroundColor: Color {
        showDropdown ? .colorPrimary : .white
    }

    private var iconColor: Color {
        showDropdown ? .white : .colorTextTabbar
    }

    // MARK: - View body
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
        // ── Icono dropdown overlay ────────────────────────────────────────
        .overlay(alignment: .bottom) {
            if showDropdown {
                iconoDropdownOverlay
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal:   .move(edge: .top).combined(with: .opacity)
                        )
                    )
                    .zIndex(100)
            }
        }
        // ── Tap gesture — same pattern as CanvasToolPickerButton ──────────
        .simultaneousGesture(
            TapGesture().onEnded {
                toggleDropdown()
            }
        )
        // ── Listen for other tools opening — close icono dropdown ─────────
        // This is the SAME receiver pattern as CanvasToolPickerButton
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
    // Same GeometryReader + zero-height frame + offset pattern as pencilDropdownOverlay
    private var iconoDropdownOverlay: some View {
        GeometryReader { geo in
            IconoDropdownView(
                showDropdown: $showDropdown,
                tool: tool,
                columnWidth: fixedWindowSize.proportionalWidth(with: .componentSize),
                toolSelected: toolSelected,
                onIconSelected: onIconSelected
            )
            .padding(.leading, .dropdownLeadingPadding)
            .offset(x: 0, y: geo.size.height + .dropdownTopPadding)
        }
        .frame(
            width: fixedWindowSize.proportionalWidth(with: .componentSize) * 4
                    + .dropdownLeadingPadding,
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
                        maxWidth: fixedWindowSize.proportionalWidth(with: .iconSize),
                        maxHeight: fixedWindowSize.proportionalHeight(with: .iconSize)
                    )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Private methods
    private func toggleDropdown() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
            showDropdown.toggle()
            if showDropdown {
                // Broadcast to close ALL other dropdowns (pen, marker, etc.)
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
}
