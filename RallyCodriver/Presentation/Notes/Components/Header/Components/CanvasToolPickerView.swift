// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct CanvasToolPickerView: View {
    // MARK: - View objects
    @ObservedObject var canvasState: CanvasState

    // MARK: - Public properties
    var tool: CanvasTool
    @Binding var activeDropdownToolId: String?
    var onToolSelected: ((CanvasTool) -> Void)? = nil

    // MARK: - Private properties
    @State private var orientation = UIDevice.current.orientation
    @State private var selectedPencilOptionId: Int? = nil
    @State private var selectedEraserOptionId: Int? = nil

    /// Currently selected color option ID in the pencil/marker dropdown.
    @State private var selectedColorId: Int? = nil
    /// Currently selected thickness option ID in the pencil/marker dropdown.
    @State private var selectedThicknessId: Int? = nil

    /// True ONLY when this is an inking tool AND its dropdown is open.
    private var showPencilDropdown: Bool {
        isInkingDropdownTool && activeDropdownToolId == tool.id
    }

    private var iconColor: Color {
        let active = tool.isActive || canvasState.currentTool.id == tool.id
        let color: Color = active ? .white : .colorTextTabbar
        let contrastColor = color.contrastColor(
            for: backgroundActiveColor,
            contrastColor: .white
        )
        return isExpandFormat ? contrastColor : (tool.selectedColorValue ?? contrastColor)
    }

    private var iconColorStroke: Color {
        let active = tool.isActive || canvasState.currentTool.id == tool.id
        let color: Color = active ? .white : .colorTextTabbar
        return color.contrastColor(for: backgroundActiveColor, contrastColor: .white)
    }

    private var backgroundColor: Color { .white }

    private var backgroundActiveColor: Color {
        (tool.isActive || canvasState.currentTool.id == tool.id) ? .colorPrimary : backgroundColor
    }

    private var isExpandFormat: Bool {
        canvasState.settingsOrientation == .landscape && tool.tool is PKInkingTool
    }

    private var inkType: PKInkingTool.InkType? {
        (tool.tool as? PKInkingTool)?.inkType
    }

    private var isInkingDropdownTool: Bool {
        inkType != nil && tool.type == .inkingTool
    }

    private var dropdownOptions: [PencilColorThicknessOption] {
        PencilColorThicknessOption.presets(for: inkType ?? .pen)
    }

    private var colorOptions: [PencilColorOption] {
        PencilColorThicknessOption.colorOptions(for: inkType ?? .pen)
    }

    private var thicknessOptions: [PencilThicknessOption] {
        PencilColorThicknessOption.thicknessOptions(for: inkType ?? .pen)
    }

    private var isDisabled: Bool {
        canvasState.isDisabled(tool)
    }

    // MARK: - View body
    var body: some View {
        ZStack {
            if isExpandFormat {
                Color.white
                    .frame(
                        maxWidth:  fixedWindowSize.proportionalWidth(with: .componentSize) * 2,
                        maxHeight: fixedWindowSize.proportionalHeight(with: .componentSize)
                    )
                    .cornerRadius(.cornerRadius)
            }

            HStack(spacing: 0) {
                // ── Main tool button ───────────────────────────────────
                CanvasToolPickerButton(
                    tool: tool,
                    iconView: iconView,
                    isDropdownEnabled: !isExpandFormat && !isInkingDropdownTool,
                    isShowDropdownOnTap: canvasState.needShowToolDropdownOnTap(tool),
                    isActiveOverride: canvasState.currentTool.id == tool.id
                ) { toolSelected in
                    if isInkingDropdownTool {
                        let newId = showPencilDropdown ? nil : tool.id
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                            activeDropdownToolId = newId
                        }
                        // Broadcasting is handled by HeaderToolbarNView via onChange(of: activeDropdownToolId)
                    } else {
                        onToolSelected?(toolSelected)
                    }
                }
                .disabled(isDisabled)
                .opacity(isDisabled ? 0.5 : 1)
                // ── Dropdowns — both anchored to bottom of this button ─
                .overlay(alignment: .bottom) {
                    if showPencilDropdown {
                        pencilDropdownOverlay
                            .transition(.asymmetric(
                                insertion: .move(edge: .top).combined(with: .opacity),
                                removal:   .move(edge: .top).combined(with: .opacity)
                            ))
                            .zIndex(100)
                    }
                }

                // ── Expand-format colour circle (landscape only) ───────
                if isExpandFormat {
                    RoundedRectangle(cornerRadius: .cornerRadius)
                        .frame(
                            maxWidth: 2,
                            maxHeight: fixedWindowSize.proportionalHeight(with: .componentSize) / 2
                        )
                        .foregroundColor(.grayMedium)

                    CanvasToolPickerButton(
                        tool: tool,
                        iconView: colorCircle(color: tool.selectedColorValue ?? .white),
                        isDropdownEnabled: true,
                        isShowDropdownOnTap: true,
                        backgroundSelectedColor: .white,
                        isActiveOverride: canvasState.currentTool.id == tool.id
                    ) { toolSelected in
                        onToolSelected?(toolSelected)
                    }
                    .disabled(isDisabled)
                    .opacity(isDisabled ? 0.5 : 1)
                }
            }
        }
        .onTapGesture { }
        .onAppear { syncSelectedPreset() }
        .onChange(of: tool.id) { _ in syncSelectedPreset() }
        // NotificationCenter coordination is handled by HeaderToolbarNView
        .background(
            Group {
                if showPencilDropdown {
                    Color.clear
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                                activeDropdownToolId = nil
                            }
                        }
                        .zIndex(99)
                }
            }
        )
    }

    // MARK: - Pencil dropdown overlay
    private var pencilDropdownOverlay: some View {
        GeometryReader { geo in
            PencilDropdownView(
                colors: colorOptions,
                thicknesses: thicknessOptions,
                selectedColorId: selectedColorId,
                selectedThicknessId: selectedThicknessId,
                columnWidth: fixedWindowSize.proportionalWidth(with: .componentSize),
                onSelectColor: { colorOption in
                    applyColor(colorOption)
                },
                onSelectThickness: { thicknessOption in
                    applyThickness(thicknessOption)
                }
            )
            .padding(.leading, .dropdownLeadingPadding)
            .offset(x: 0, y: geo.size.height + .dropdownTopPadding)
        }
        .frame(
            width: fixedWindowSize.proportionalWidth(with: .componentSize) * 2
                    + .dropdownLeadingPadding,
            height: 0
        )
    }


    // MARK: - Sync selection from tool's current color and width
    private func syncSelectedPreset() {
        guard isInkingDropdownTool,
              let inkTool = tool.tool as? PKInkingTool else { return }

        // Sync color
        let matchedColor = colorOptions.first {
            $0.uiColor.cgColor == inkTool.color.cgColor
            || $0.uiColor.withAlphaComponent(1) == inkTool.color.withAlphaComponent(1)
        }
        selectedColorId = matchedColor?.id

        // Sync thickness
        let matchedThickness = thicknessOptions.first {
            $0.lineWidth == inkTool.width
        }
        selectedThicknessId = matchedThickness?.id

        // Keep legacy property in sync for any code that still references it
        selectedPencilOptionId = matchedColor?.id
    }

    // MARK: - Apply selected color (keeps current thickness)
    private func applyColor(_ colorOption: PencilColorOption) {
        let isColorChanged = selectedColorId != colorOption.id

        selectedColorId = colorOption.id
        selectedPencilOptionId = colorOption.id

        // When the color changes, require a new thickness selection
        // before the dropdown can auto-close.
        if isColorChanged {
            selectedThicknessId = nil
        }

        let currentWidth = currentLineWidth
        var updated = tool
        updated.apply(color: colorOption.uiColor, lineWidth: currentWidth)
        onToolSelected?(updated)
        canvasState.updateCurrentTool(updated)

        closeDropdownIfBothSelected()
    }

    // MARK: - Apply selected thickness (keeps current color)
    private func applyThickness(_ thicknessOption: PencilThicknessOption) {
        selectedThicknessId = thicknessOption.id

        let currentColor = (tool.tool as? PKInkingTool)?.color ?? UIColor.black
        var updated = tool
        updated.apply(color: currentColor, lineWidth: thicknessOption.lineWidth)
        onToolSelected?(updated)
        canvasState.updateCurrentTool(updated)

        closeDropdownIfBothSelected()
    }

    // MARK: - Close dropdown when both color and thickness are selected
    private func closeDropdownIfBothSelected() {
        guard selectedColorId != nil, selectedThicknessId != nil else { return }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
            activeDropdownToolId = nil
        }
    }

    // MARK: - Current line width from the tool
    private var currentLineWidth: CGFloat {
        if let inkTool = tool.tool as? PKInkingTool {
            return inkTool.width
        }
        // Fallback: use the first thickness option
        return thicknessOptions.first?.lineWidth ?? Constants.pencilMinSize
    }

    // MARK: - Icon views
    private var iconView: some View {
        VStack {
            if let icon = tool.icon {
                ZStack {
                    if !isExpandFormat {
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
                    if let stroke = tool.iconStroke {
                        stroke
                            .resizable()
                            .renderingMode(.template)
                            .foregroundColor(iconColorStroke)
                            .frame(
                                maxWidth:  fixedWindowSize.proportionalWidth(with: .iconSize),
                                maxHeight: fixedWindowSize.proportionalHeight(with: .iconSize)
                            )
                    }
                }
            } else if tool.type == .lineWidthTool {
                girthRectangle(
                    index: canvasState.lineWidthForCurrentTool,
                    showSelected: false
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func colorCircle(color: Color) -> some View {
        Circle()
            .foregroundColor(color)
            .aspectRatio(1, contentMode: .fit)
            .frame(
                maxWidth:  fixedWindowSize.proportionalWidth(with: .colorSize),
                maxHeight: fixedWindowSize.proportionalHeight(with: .colorSize)
            )
            .overlay(Circle().stroke(Color.colorTextPrimary, lineWidth: 1))
            .padding([.top, .bottom], 8)
    }

    private func girthRectangle(index: Int, showSelected: Bool = true) -> some View {
        Rectangle()
            .foregroundColor(
                (tool.indexSizeSelectedValue == index && showSelected)
                    ? .colorPrimary : .black
            )
            .frame(
                maxWidth:  fixedWindowSize.proportionalWidth(with: .lineSize),
                maxHeight: Constants.lineWidthPickerSizes[index]
            )
            .padding([.top, .bottom], .cornerRadius)
    }
}

// MARK: - Private CGFloat constants
private extension CGFloat {
    static let componentSize:     CGFloat = 94
    static let colorSize:         CGFloat = 60
    static let iconSize:          CGFloat = 50
    static let lineSize:          CGFloat = 60
    static let cornerRadius:      CGFloat = 8
    static let dropdownTopPadding: CGFloat = 8
    static let dropdownLeadingPadding: CGFloat = 16
}

// MARK: - CanvasTool convenience mutating helper
extension CanvasTool {
    mutating func apply(color: UIColor, lineWidth: CGFloat) {
        guard let inkingTool = tool as? PKInkingTool else { return }
        self.tool = PKInkingTool(inkingTool.inkType, color: color, width: lineWidth)
    }
}
