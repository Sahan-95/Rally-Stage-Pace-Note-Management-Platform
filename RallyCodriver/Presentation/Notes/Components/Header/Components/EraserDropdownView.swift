// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct EraserDropdownView: View {

    // MARK: - Public properties
    @Binding var showDropdown: Bool
    @Binding var lastSelectedSubTool: EraserDropdownToolButton.EraserSubToolType
    var tool: CanvasTool
    /// Width of a single column. Both columns share this same width so the
    /// dropdown panel matches the toolbar icon button width (×2).
    var columnWidth: CGFloat
    /// Height of a single row. Matches the toolbar icon button height.
    var rowHeight: CGFloat
    /// The eraser type configured in settings (pixel or stroke/vector).
    /// When the user re-selects the eraser from the dropdown, this determines
    /// whether a pixel eraser or a vector (trazo) eraser is created.
    var toolEraserType: ToolEraserType
    var onToolSelected: (CanvasTool) -> Void

    // MARK: - Layout constants
    private let cornerRadius: CGFloat = 12
    private let dividerColor  = Color.gray.opacity(0.25)
    private let iconPadding:  CGFloat = 8
    private let iconCornerRadius: CGFloat = 10
    private let panelPadding: CGFloat = 8
    private let itemSpacing: CGFloat = 4

    /// Total panel width = two columns side-by-side + panel padding.
    private var panelWidth: CGFloat { columnWidth * 2 + panelPadding * 2 }

    // MARK: - View body
    var body: some View {
        // ── Dropdown panel ────────────────────────────────────────────
        HStack(spacing: itemSpacing) {
            // Option 1 — Inking Corrector
            dropdownItem(
                icon: .iconNotesCorrector,
                isSelected: lastSelectedSubTool == .inkingCorrector
            ) {
                selectInkingCorrector()
            }

            // Option 2 — Vector Eraser
            dropdownItem(
                icon: .iconPixelTrazoCorrector,
                isSelected: lastSelectedSubTool == .pixelEraser
            ) {
                selectPixelEraser()
            }
        }
        .padding(panelPadding)
        .frame(height: rowHeight + panelPadding * 2)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.18), radius: 12, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(Color.gray.opacity(0.25), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    // MARK: - Private views
    private func dropdownItem(
        icon: Image,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: iconCornerRadius)
                    .fill(
                        isSelected
                            ? Color.colorPrimary.opacity(0.12)
                            : Color.gray.opacity(0.08)
                    )

                icon
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .foregroundColor(.colorTextTabbar)
                    .padding(iconPadding)
            }
            .frame(width: columnWidth, height: rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Actions
    private func selectInkingCorrector() {
        lastSelectedSubTool = .inkingCorrector
        closeDropdown()

        // Preserve the user's previously selected size index if available,
        // otherwise default to the maximum size.
        let selectedIndex = tool.type == .eraserDropdownTool && tool.sizes == Constants.correctorSizes
            ? tool.indexSizeSelectedValue
            : Constants.correctorDefaultSizeIndex

        let correctorTool = CanvasTool(
            id: tool.id,
            type: .eraserDropdownTool,
            tool: PKInkingTool(
                .pen,
                color: Color.toolCorrectorWhite.uiColor(),
                width: Constants.correctorSizes[safe: selectedIndex] ?? Constants.correctorMaxSize
            ),
            values: [
                Color.toolCorrectorGray,
                Color.toolCorrectorWhite,
                Color.toolCorrectorSepia
            ],
            sizes: Constants.correctorSizes,
            indexSizeSelectedValue: selectedIndex,
            isSelectable: true
        )
        onToolSelected(correctorTool)
    }

    private func selectPixelEraser() {
        lastSelectedSubTool = .pixelEraser
        closeDropdown()

        // Preserve the user's previously selected size index if available,
        // otherwise default to the maximum size.
        let selectedIndex = tool.type == .eraserDropdownTool && tool.sizes == Constants.eraserSizes
            ? tool.indexSizeSelectedValue
            : Constants.eraserSizes.count - 1

        // Create the appropriate PKEraserTool based on the configured eraser type.
        // - .pixel  → .fixedWidthBitmap (erases pixels in a fixed-width circle)
        // - .vector → .vector (removes entire strokes at once — "trazo" mode)
        let eraserTool: PKEraserTool = {
            switch toolEraserType {
                case .vector:
                    return PKEraserTool(.vector)
                case .pixel:
                    return PKEraserTool(
                        .fixedWidthBitmap,
                        width: Constants.eraserSizes[safe: selectedIndex] ?? Constants.eraserMaxSize
                    )
            }
        }()

        // Note: PKEraserTool does not accept a color parameter — the white color
        // is stored in `values` so that any colour-aware UI can reference it,
        // consistent with how the inking corrector exposes its colour palette.
        let eraserCanvasTool = CanvasTool(
            id: tool.id,
            type: .eraserDropdownTool,
            tool: eraserTool,
            values: [Color.toolCorrectorWhite as AnyHashable],
            sizes: Constants.eraserSizes,
            indexSizeSelectedValue: selectedIndex,
            isSelectable: true
        )
        onToolSelected(eraserCanvasTool)
    }

    private func closeDropdown() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
            showDropdown = false
        }
        onShowDropDown(nil)
    }
}
