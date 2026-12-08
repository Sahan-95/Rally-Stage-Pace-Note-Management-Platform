// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct ToolConfiguratorView: View {
    // MARK: - View objects
    
    // MARK: - Private properties
    @Binding var tool: CanvasTool
    var isForMagicButtons: Bool = false
    
    // MARK: - View body
    var body: some View {
        HStack(spacing: .paddingBig) {
            tool
                .iconStroke?
                .resizable()
                .frame(
                    width: fixedWindowSize.proportionalWidth(with: .iconSize),
                    height: fixedWindowSize.proportionalHeight(with: .iconSize)
                )
                .padding(.vertical, .paddingMedium)
            
            Divider()
                .frame(maxHeight: .dividerHeight)
            
            
            ToolConfiguratorDropdownButton(tool: $tool, toolConfiguratorType: .color)
                .padding(.paddingSmall)
            
            Divider()
                .frame(maxHeight: .dividerHeight)
            ToolConfiguratorDropdownButton(tool: $tool, toolConfiguratorType: .size)
                .padding(.paddingSmall)
        }
        .padding(.horizontal, .paddingBig)
        .frame(width:fixedWindowSize.proportionalWidth(with: .componentWidth))
        .background(
            RoundedRectangle(cornerRadius: .cornerRadius )
                .stroke(Color.grayDarkest)
        )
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
                if tool.values.isEmpty { tool.values.append(Color.white) }
                return tool.values[0] as? Color ?? Color.clear
            },
            set: { newValue in
                tool.values[0] = newValue
                tool = tool.copyUpdated(with: newValue, index: 0)
                tool.indexSelectedValue = 0
            }
        )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentWidth: CGFloat = 464
    static let cornerRadius: CGFloat = 8
    static let paddingBig: CGFloat = 16
    static let paddingMedium: CGFloat = 8
    static let paddingSmall: CGFloat = 4
    static let dividerHeight: CGFloat = 40
    static let iconSize: CGFloat = 60
    static let colorSize: CGFloat = 100
}

struct ToolConfiguratorView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            ToolConfiguratorView(
                tool: .constant(tool),
                isForMagicButtons: true
            )
        }
    }
}
