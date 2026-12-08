// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct ToolColorSelectorView: View {
    // MARK: - Public properties
    @Binding var tool: CanvasTool
    var onColorTap: () -> Void
    
    // MARK: - View body
    var body: some View {
        VStack(spacing: .paddingBig) {
            ForEach(tool.values.indices, id: \.self) { index in
                colorSelector(index)
                    .padding(.top, index == 0 ? .padding : 0)
                    .padding(.bottom, (index == (tool.values.count - 1) && tool.values.count >= 4)  ? .padding : 0)
            }
            
            if tool.values.count < 4 {
                addButton
            }
        }
    }
    
    // MARK: - Private views
    private var addButton: some View {
        Button {
            addColor()
        } label: {
            Image.iconAdd
                .resizable()
                .frame(
                    width: fixedWindowSize.proportionalWidth(with: .colorSize),
                    height: fixedWindowSize.proportionalHeight(with: .colorSize)
                )
        }
        .padding(.bottom, .padding)
    }
    
    private func colorSelector(_ index: Int) -> some View {
        ColorPicker(
            "",
            selection: getColorBinding(index: index)
        )
        .labelsHidden()
        .frame(
            width: fixedWindowSize.proportionalWidth(with: .colorSize),
            height: fixedWindowSize.proportionalHeight(with: .colorSize)
        )
        .contextMenu {
            Button(String.delete) {
                tool.values.remove(at: index)
            }
            Button(String.default) {
                tool = tool.copyUpdated(with: getColorBinding(index: index).wrappedValue, index: index)
                tool.indexSelectedValue = index
                onColorTap()
            }
        }
    }
    
    // MARK: - Private functions
    private func addColor() {
        if tool.values.count < 4 {
            tool.values.append(Color.white)
        }
    }
    
    private func getColorBinding(index: Int) -> Binding<Color> {
        Binding<Color>(
            get: { tool.values[index] as? Color ?? Color.clear },
            set: { newValue in
                tool.values[index] = newValue
                tool = tool.copyUpdated(with: getColorBinding(index: index).wrappedValue, index: index)
                tool.indexSelectedValue = index
            }
        )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let colorPickerSize: CGFloat = 60
    static let colorSize: CGFloat = 60
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 8
    static let smallPadding: CGFloat = 4
    static let paddingBig: CGFloat = 16
}

struct ToolColorSelectorView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            ToolColorSelectorView(
                tool: .constant(tool), onColorTap: {}
            )
        }
        .padding(8)
        .background(Color.green)
    }
}
