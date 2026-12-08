// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct MagicButtonToolConfiguratorView: View {
    
    @Binding var tool: CanvasTool
    @State private var toolEraserType: ToolEraserType = .pixel
    
    // MARK: - View body
    var body: some View {
        HStack(spacing: .paddingBig) {
            ToolConfiguratorDropdownButton(tool: $tool, toolConfiguratorType: .tool)
            
            Divider()
                .frame(maxHeight: .dividerHeight)
            if tool.type == .eraserTool || tool.type == .vectorEraserTool {
                
                SettingsSelectorView(
                    title: "",
                    selectedOption: $toolEraserType,
                    options: [.init(title: .pixel,
                                    data: ToolEraserType.pixel),
                              .init(title: .stroke,
                                    data: .vector)]
                )
                .frame(
                    height: fixedWindowSize.proportionalHeight(with: .colorSize)
                )
                .onChange(of: toolEraserType) { newValue in
                    // Replace tool type but preserve user-specific selections (id, active state, selected size and custom sizes)
                    let existing = tool
                    var replacement: CanvasTool = (toolEraserType == .pixel) ? Constants.pixelEraserDefault : Constants.vectorEraserDefault
                    replacement.id = existing.id
                    replacement.isSelectable = existing.isSelectable
                    replacement.indexSizeSelectedValue = existing.indexSizeSelectedValue
                    if !existing.sizes.isEmpty {
                        replacement.sizes = existing.sizes
                    }
                    if existing.isActive && !replacement.isActive {
                        replacement.toogleIsActive()
                    }
                    // Ensure internal PK tool width matches the preserved selected size
                    replacement.updateSelectedSizeValue(replacement.indexSizeSelectedValue)
                    tool = replacement
                }
            } else if tool.type == .splitTime {
                Text(verbatim: .splitDescription)
                    .font(.regular18)
                    .padding()
            } else {
                magicButtonColorSelector()
                Divider()
                    .frame(maxHeight: .dividerHeight)
                ToolConfiguratorDropdownButton(tool: $tool, toolConfiguratorType: .size)
                    .padding(.paddingSmall)
            }
        }
        .padding(.horizontal, .paddingBig)
        .background(
            RoundedRectangle(
                cornerRadius: .cornerRadius
            )
            .stroke(Color.grayDarkest)
        )
        .onChange(of: tool.type) { newValue in
            // Detect eraser type from the underlying PKEraserTool
            if let eraserTool = tool.tool as? PKEraserTool {
                toolEraserType = (eraserTool.eraserType == .vector) ? .vector : .pixel
            } else {
                toolEraserType = .pixel
            }
        }
        .onAppear {
            // Detect eraser type from the underlying PKEraserTool on initial load
            if let eraserTool = tool.tool as? PKEraserTool {
                toolEraserType = (eraserTool.eraserType == .vector) ? .vector : .pixel
            }
        }
    }
    
    // MARK: - Private Views
    private func magicButtonColorSelector() -> some View {
        ColorPicker(
            "",
            selection: getColorBinding()
        )
        .labelsHidden()
        .frame(
            width: fixedWindowSize.proportionalWidth(with: .colorSize),
            height: fixedWindowSize.proportionalHeight(with: .colorSize)
        )
    }
    
    // MARK: - Private Functions
    private func getColorBinding() -> Binding<Color> {
        Binding<Color>(
            get: {
                tool.selectedColorValue ?? Color.white
            },
            set: { newValue in
                tool = tool.copyUpdated(with: newValue, index: 0)
                tool.indexSelectedValue = 0
            }
        )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let paddingBig: CGFloat = 16
    static let paddingMedium: CGFloat = 8
    static let paddingSmall: CGFloat = 4
    static let dividerHeight: CGFloat = 40
    static let iconSize: CGFloat = 60
    static let colorSize: CGFloat = 100
}
struct MagicButtonToolConfiguratorView_Previews: PreviewProvider {
    static var previews: some View {
        MagicButtonToolConfiguratorView(tool: .constant(.init(type: .eraserTool)))
    }
}
