// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

// MARK: - PencilDropdownView
struct PencilDropdownView: View {

    // MARK: Public
    var colors: [PencilColorOption]
    var thicknesses: [PencilThicknessOption]
    var selectedColorId: Int?
    var selectedThicknessId: Int?
    var columnWidth: CGFloat
    var onSelectColor: (PencilColorOption) -> Void
    var onSelectThickness: (PencilThicknessOption) -> Void

    // MARK: Layout constants
    private let rowHeight:    CGFloat = 48
    private let dotSize:      CGFloat = 28
    private let cornerRadius: CGFloat = 12
    private let dividerColor  = Color.gray.opacity(0.18)

    private var panelWidth: CGFloat { columnWidth * 2 }

    var body: some View {
        // ── Dropdown panel ────────────────────────────────────────────
        VStack(spacing: 0) {
            ForEach(Array(colors.enumerated()), id: \.element.id) { index, color in
                rowView(
                    color: color,
                    thickness: thicknesses[safe: index],
                    isLast: index == colors.count - 1
                )
            }
        }
        .frame(width: panelWidth)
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

    // MARK: - Selected color
    /// Resolves the currently selected `PencilColorOption`, falling back to the
    /// first available color when none is explicitly selected.
    private var selectedColor: PencilColorOption {
        colors.first { $0.id == selectedColorId } ?? colors.first ?? PencilColorOption(id: -1, color: .black, uiColor: .black, displayName: "Black")
    }

    // MARK: - Row
    private func rowView(
        color: PencilColorOption,
        thickness: PencilThicknessOption?,
        isLast: Bool
    ) -> some View {
        let isColorSelected = selectedColorId == color.id
        let isThicknessSelected = thickness != nil && selectedThicknessId == thickness?.id

        return HStack(spacing: 0) {
            // ── Left cell: colour dot ──────────────────────────────
            colorCell(color: color, isSelected: isColorSelected)

            // ── Vertical divider ──────────────────────────────────
            Rectangle()
                .fill(dividerColor)
                .frame(width: 1, height: rowHeight * 0.55)

            // ── Right cell: thickness line (always uses selected color) ──
            if let thickness {
                thicknessCell(
                    thickness: thickness,
                    color: selectedColor,
                    isSelected: isThicknessSelected
                )
            } else {
                Color.clear
                    .frame(width: columnWidth, height: rowHeight)
            }
        }
        .overlay(alignment: .bottom) {
            if !isLast {
                Rectangle()
                    .fill(dividerColor)
                    .frame(height: 1)
            }
        }
    }

    // MARK: - Color cell
    private func colorCell(color: PencilColorOption, isSelected: Bool) -> some View {
        Button {
            onSelectColor(color)
        } label: {
            ZStack {
                if isSelected {
                    RoundedRectangle(cornerRadius: 0)
                        .fill(color.color.opacity(0.08))
                }
                Circle()
                    .fill(color.color)
                    .frame(width: dotSize, height: dotSize)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                isSelected ? color.color : Color.gray.opacity(0.35),
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
            }
            .frame(width: columnWidth, height: rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Thickness cell
    private func thicknessCell(
        thickness: PencilThicknessOption,
        color: PencilColorOption,
        isSelected: Bool
    ) -> some View {
        Button {
            onSelectThickness(thickness)
        } label: {
            ZStack {
                if isSelected {
                    RoundedRectangle(cornerRadius: 0)
                        .fill(Color.colorPrimary.opacity(0.08))
                }
                RoundedRectangle(cornerRadius: thickness.lineWidth / 2)
                    .fill(color.color)
                    .frame(width: columnWidth * 0.45, height: thickness.lineWidth)
            }
            .frame(width: columnWidth, height: rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
struct PencilDropdownView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            Text("Pen").font(.caption)
            PencilDropdownView(colors: PencilColorOption.penDefaults,
                               thicknesses: PencilThicknessOption.penDefaults,
                               selectedColorId: 1,
                               selectedThicknessId: 0,
                               columnWidth: 94,
                               onSelectColor: { _ in },
                               onSelectThickness: { _ in })

            Text("Marker").font(.caption)
            PencilDropdownView(colors: PencilColorOption.markerDefaults,
                               thicknesses: PencilThicknessOption.markerDefaults,
                               selectedColorId: 0,
                               selectedThicknessId: 1,
                               columnWidth: 94,
                               onSelectColor: { _ in },
                               onSelectThickness: { _ in })
        }
        .padding()
        .background(Color.gray.opacity(0.3))
        .previewLayout(.sizeThatFits)
    }
}
