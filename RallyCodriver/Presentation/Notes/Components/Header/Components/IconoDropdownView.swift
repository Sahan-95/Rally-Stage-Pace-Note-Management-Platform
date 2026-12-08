// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct IconoDropdownView: View {

    // MARK: - Public properties
    @Binding var showDropdown: Bool
    var tool: CanvasTool
    /// Width of a single column. Each icon cell matches the toolbar icon
    /// button width so the dropdown grid aligns with the toolbar.
    var columnWidth: CGFloat
    var toolSelected: ((CanvasTool) -> Void)?
    var onIconSelected: ((IconoItem) -> Void)?

    // MARK: - Private properties
    private let iconRows: [[IconoItem]] = [
        [
            IconoItem(image: .iconHome,          name: "Home",           assetName: "ic_home"),
            IconoItem(image: .iconBridge,        name: "Bridge",         assetName: "ic_bridge"),
            IconoItem(image: .iconUtilityPole,   name: "Utility Pole",   assetName: "ic_utility_pole"),
            IconoItem(image: .iconRoundRoad,     name: "Round Road",     assetName: "ic_round_road"),
        ],
        [
            IconoItem(image: .iconTree,          name: "Tree",           assetName: "ic_tree"),
            IconoItem(image: .iconElectricPlug,    name: "Electric Plug",    assetName: "ic_electric_plug"),
            IconoItem(image: .iconRoadBend,      name: "Road Bend",      assetName: "ic_road_bend"),
            IconoItem(image: .iconTrianglarRoad, name: "Triangular Road", assetName: "ic_triangular_road"),
        ]
    ]

    // MARK: - Layout constants
    private let cornerRadius: CGFloat = 12
    private let rowSpacing:    CGFloat = 4
    private let columnSpacing: CGFloat = 4
    private let gridPadding:   CGFloat = 8
    private let iconPadding:   CGFloat = 8
    private let iconCornerRadius: CGFloat = 10

    /// Number of columns in the icon grid.
    private var columnCount: Int { iconRows.first?.count ?? 1 }

    /// Total panel width = N columns + spacing + grid padding.
    private var panelWidth: CGFloat {
        CGFloat(columnCount) * columnWidth
            + CGFloat(columnCount - 1) * columnSpacing
            + gridPadding * 2
    }

    // MARK: - View body
    var body: some View {
        // ── Icon grid — white background matching PencilDropdownView style ──
        VStack(spacing: rowSpacing) {
            ForEach(0..<iconRows.count, id: \.self) { rowIndex in
                HStack(spacing: columnSpacing) {
                    ForEach(iconRows[rowIndex]) { item in
                        iconButton(item: item)
                    }
                }
            }
        }
        .padding(gridPadding)
        .frame(width: panelWidth)
        .background(
            // ← matches PencilDropdownView background exactly
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.18), radius: 12, x: 0, y: 4)
        )
        .overlay(
            // ← matches PencilDropdownView border exactly
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(Color.gray.opacity(0.25), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    // MARK: - Private views
    private func iconButton(item: IconoItem) -> some View {
        Button {
            onIconSelected?(item)
            toolSelected?(tool)
            showDropdown = false
            onShowDropDown(nil)
        } label: {
            item.image
                .resizable()
                .renderingMode(IconStampData.shouldRenderWithOriginalColor(assetName: item.assetName) ? .original : .template)
                .scaledToFit()
                .foregroundColor(IconStampData.shouldRenderWithOriginalColor(assetName: item.assetName) ? nil : .colorTextTabbar)
                .padding(iconPadding)
                .frame(width: columnWidth, height: columnWidth)
                .background(Color.gray.opacity(0.08))   // ← subtle tint on white
                .cornerRadius(iconCornerRadius)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - IconoItem model
struct IconoItem: Identifiable {
    let id = UUID()
    let image: Image
    let name: String
    let assetName: String
}

// MARK: - Private CGFloat constants
private extension CGFloat {
    static let iconPadding: CGFloat = 8
    static let iconCornerRadius: CGFloat = 10
}
