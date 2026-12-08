// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct ToolSizeSelectorView: View {
    // MARK: - Private properties
    @State private var showPopUp = false
    @State private var selectedIndex = 0
    @State private var widthRectangleDemo = 2.0
    
    // MARK: - Public properties
    @Binding var tool: CanvasTool
    var onSizeTap: () -> Void
    // MARK: - View body
    var body: some View {
        VStack() {
            ForEach(tool.sizes.indices, id: \.self) { index in
                rectangleButton(index: index)
                    .simultaneousGesture(LongPressGesture().onEnded({ _ in
                        widthRectangleDemo = tool.sizes[index]
                        selectedIndex = index
                        showPopUp.toggle()
                    }))
            }
        }
    }
    
    // MARK: - Private views
    private func rectangleButton(index: Int) -> some View {
        Button {
            withAnimation {
                tool.updateSelectedSizeValue(index)
                onSizeTap()
            }
        } label: {
            HStack {
                girthRectangle(index: index)
            }
            .frame(
                height: fixedWindowSize.proportionalHeight(with: .lineSize)
            )
        }
        .popup(isPresented: $showPopUp) {
            widthSelector(index: selectedIndex)
        }
    }
    
    private func girthRectangle(index: Int) -> some View {
        Rectangle()
            .foregroundColor(tool.indexSizeSelectedValue == index ? Color.colorPrimary : .black)
            .frame(
                maxWidth: fixedWindowSize.proportionalWidth(with: .lineSize),
                maxHeight: Constants.lineWidthPickerSizes[index])
    }
    
    private func girthRectangle(width: CGFloat) -> some View {
        Rectangle()
            .foregroundColor(.black)
            .frame(
                maxWidth: fixedWindowSize.proportionalWidth(with: .lineSize),
                maxHeight: width)
    }
    
    private func widthSelector(index: Int) -> some View {
        VStack {
            Spacer()
            
            VStack(spacing: .padding) {
                Text(String.size)
                    .font(.bold22)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.top)
                    .padding(.horizontal)
                
                VStack(alignment: .center) {
                    girthRectangle(width: widthRectangleDemo)
                        .padding(.paddingBig)
                    stepper(index: index)
                }
                .padding(.vertical, .padding)
                .padding(.horizontal)
                .frame(maxWidth: fixedWindowSize.width / 2)
                .background(Color.colorBackgroundGrayLight)
                
                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: String.continue)) {
                        tool.sizes[index] = widthRectangleDemo
                        showPopUp.toggle()
                    }
                }
            }
            .padding(.vertical)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
            
            Spacer()
        }
        .padding(.horizontal)
    }
    
    private func stepper(index: Int) -> some View {
        let minSize = index > 0 ? tool.sizes[index - 1] : 2
        let maxSize = index < tool.sizes.count - 1 ? tool.sizes[index + 1] : (tool.sizes[index] * 2)
        
        return HStack {
            Button(action: {
                if minSize <= widthRectangleDemo {
                    widthRectangleDemo -= 1
                }
            }, label: {
                Image(systemName: .iconMinus)
                    .renderingMode(.template)
                    .foregroundStyle(
                        Color.colorPrimary
                            .opacity(widthRectangleDemo <= minSize ? 0.2 : 1)
                    )
                    .padding()
            })
            .disabled(widthRectangleDemo <= minSize)
            Divider()
                .frame(maxHeight: .dividerHeight)
            Button(action: {
                if maxSize >= widthRectangleDemo {
                    widthRectangleDemo += 1
                }
            }, label: {
                Image(systemName: .iconPlus)
                    .renderingMode(.template)
                    .foregroundStyle(
                        Color.colorPrimary
                            .opacity(widthRectangleDemo >= maxSize ? 0.2 : 1)
                    )
                    .padding()
            })
            .disabled(widthRectangleDemo >= maxSize)
        }
        .background(Color.white)
        .clipShape(
            RoundedRectangle(
                cornerSize: CGSize(
                    width: .cornerRadius,
                    height: .cornerRadiusHeight
                )
            )
        )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let lineSize: CGFloat = 60
    static let cornerRadius: CGFloat = 8
    static let cornerRadiusHeight: CGFloat = 16
    static let dividerHeight: CGFloat = 20
    static let padding: CGFloat = 8
    static let paddingBig: CGFloat = 16
}

// MARK: - Private extension String
private extension String {
    static let iconMinus: String = "minus"
    static let iconPlus: String = "plus"
}

struct ToolSizeSelectorView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            ToolSizeSelectorView(tool: .constant(tool), onSizeTap: {})
        }
        .padding(8)
        .background(Color.colorBackgroundLightest)
    }
}
