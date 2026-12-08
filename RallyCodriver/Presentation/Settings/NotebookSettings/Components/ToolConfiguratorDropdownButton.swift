// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

enum ToolConfiguratorType {
    case color
    case size
    case tool
}

struct ToolConfiguratorDropdownButton: View {
    // MARK: - Public properties
    @Binding var tool: CanvasTool
    var toolConfiguratorType: ToolConfiguratorType = .tool
    @State var showDropdown = false
    
    // MARK: - View body
    var body: some View {
        Button {
            showDropdown.toggle()
        } label: {
            switch toolConfiguratorType {
                case .color:
                    colorCircle(color: tool.selectedColorValue ?? Color.white)
                        .padding(.padding)
                        .frame(
                            maxWidth: fixedWindowSize.proportionalWidth(with: .componentSize),
                            maxHeight: fixedWindowSize.proportionalHeight(with: .componentSize)
                        )
                case .size:
                    HStack {
                        girthRectangle(index: tool.indexSizeSelectedValue)
                    }
                    .frame(
                        width: fixedWindowSize.proportionalWidth(with: .componentSize),
                        height: fixedWindowSize.proportionalHeight(with: .componentSize)
                    )
                    .frame(
                        maxWidth: fixedWindowSize.proportionalWidth(with: .componentSize),
                        maxHeight: fixedWindowSize.proportionalHeight(with: .componentSize)
                    )
                case .tool:
                    if tool.type == .splitTime {
                        Image.iconNotesChronoDark
                            .resizable()
                            .frame(
                                width: fixedWindowSize.proportionalWidth(with: .toolIconSize),
                                height: fixedWindowSize.proportionalHeight(with: .toolIconSize)
                            )
                    } else {
                        tool.iconStroke?
                            .resizable()
                            .frame(
                                width: fixedWindowSize.proportionalWidth(with: .toolIconSize),
                                height: fixedWindowSize.proportionalHeight(with: .toolIconSize)
                            )
                    }
            }
        }
        .frame(
            maxWidth: fixedWindowSize.proportionalWidth(with: .componentSize),
            maxHeight: fixedWindowSize.proportionalHeight(with: .componentSize)
        )
        .background(Color.white)
        .cornerRadius(.cornerRadius)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [.clear, showDropdown ? Color.grayLight : .clear]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .overlay(alignment: .top) {
            if showDropdown {
                switch toolConfiguratorType {
                    case .color:
                        ToolColorSelectorView(
                            tool: $tool,
                            onColorTap: { showDropdown.toggle() }
                        )
                        .frame(width: fixedWindowSize.proportionalWidth(with: .componentSize))
                        .background(Color.grayLight)
                        .padding(.top, fixedWindowSize.proportionalHeight(with: .componentSize))
                        .cornerRadius(.cornerRadius, corners: [.bottomLeft, .bottomRight])
                    case .size:
                        ToolSizeSelectorView(tool: $tool, onSizeTap: { showDropdown.toggle() })
                            .frame(width: fixedWindowSize.proportionalWidth(with: .componentSize))
                            .background(Color.grayLight)
                            .padding(.top, fixedWindowSize.proportionalHeight(with: .componentSize))
                            .cornerRadius(.cornerRadius, corners: [.bottomLeft, .bottomRight])
                    case .tool:
                        ToolTypeSelectorView(tool: $tool, onTypeTap: { showDropdown.toggle() })
                            .frame(width: fixedWindowSize.proportionalWidth(with: .componentSize))
                            .background(Color.grayLight)
                            .padding(.top, fixedWindowSize.proportionalHeight(with: .componentSize))
                            .cornerRadius(.cornerRadius, corners: [.bottomLeft, .bottomRight])
                }
            }
        }
    }
    
    // MARK: - Private Views
    private func girthRectangle(index: Int) -> some View {
        Rectangle()
            .foregroundColor(.black)
            .frame(
                maxWidth: fixedWindowSize.proportionalWidth(with: .lineSize),
                maxHeight: Constants.lineWidthPickerSizes[index])
    }
    
    private func colorCircle(color: Color) -> some View {
        Circle()
            .foregroundColor(color)
            .frame(
                width: fixedWindowSize.proportionalWidth(with: .colorSize),
                height: fixedWindowSize.proportionalHeight(with: .colorSize))
            .overlay(
                Circle()
                    .stroke(Color.colorTextPrimary,
                            lineWidth: 1)
            )
            .padding([.top, .bottom], 8)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentSize: CGFloat = 94
    static let toolIconSize: CGFloat = 80
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 8
    static let colorSize: CGFloat = 60
    static let lineSize: CGFloat = 60
}

struct ToolConfiguratorDropdownButton_Previews: PreviewProvider {
    static var previews: some View {
        HStack(spacing: 32) {
            ToolConfiguratorDropdownButton(tool: .constant(tool))
            ToolConfiguratorDropdownButton(tool: .constant(tool), toolConfiguratorType: .size)
            ToolConfiguratorDropdownButton(tool: .constant(tool), toolConfiguratorType: .tool)
        }
    }
}
