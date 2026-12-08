// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct MagicButtonEditorView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented
    
    // MARK: - Public properties
    @Binding var magicTools: [CanvasTool?]
    
    // MARK: - Private properties
    @State private var toolToAdd: CanvasTool = .init(type: .inkingTool, values: [Color.red], sizes: Constants.pencilSizes)
    @State private var selectedButtonIndex = 0
    @State private var magicToolsBackup: [CanvasTool?]
    
    init(magicTools: Binding<[CanvasTool?]>) {
        _magicTools = magicTools
        _magicToolsBackup = State(initialValue: magicTools.wrappedValue)
    }
    
    // MARK: - View body
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: .spacing) {
                Text(String.magicButtonEditor)
                    .font(.bold22)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.top)
                    .padding(.horizontal)
                
                
                HStack {
                    VStack {
                        Text(String.selectTool)
                            .font(.bold22)
                            .foregroundColor(.colorTextTabbar)
                            .padding()
                        
                        MagicButtonToolConfiguratorView(tool: $toolToAdd)
                        Spacer()
                        ActionButton(
                            data: .init(title: .add),
                            action: {
                                magicTools[selectedButtonIndex] = toolToAdd
                            }
                        )
                        .padding()
                    }
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .cornerRadius(.cornerRadius)
                    .padding()
                    Spacer()
                    
                    magicButtonDemoView
                        .padding(.trailing)
                }
                .frame(maxWidth: fixedWindowSize.width * .widthToScreenRatio, maxHeight: fixedWindowSize.height * .heightToScreenRatio)
                .background(Color.colorBackgroundGrayLight)
                
                HStack(spacing: .spacing) {
                    ActionButton(data: .init(title: String.cancel)) {
                        magicTools = magicToolsBackup
                        popupIsPresented?.wrappedValue.toggle()
                    }
                    ActionButton(data: .init(title: String.save)) {
                        popupIsPresented?.wrappedValue.toggle()
                    }
                }
            }
            .padding(.vertical)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
            
            Spacer()
        }
        .padding(.horizontal)
        .onAppear {
            toolToAdd = magicTools[0] ?? .init(type: .inkingTool, values: [Color.red], sizes: Constants.pencilSizes)
        }
    }
    
    // MARK: - Private views
    private var magicButtonDemoView: some View {
        VStack(spacing: 0) {
            ForEach(magicTools.indices, id: \.self) { index in
                buttonView(toolAction: magicTools[index], index: index)
            }
            
            Image.iconNotesBars
                .resizable()
                .frame(
                    width: fixedWindowSize.proportionalWidth(with: .barsWidthSize),
                    height: fixedWindowSize.proportionalHeight(with: .barsHeightSize)
                )
                .padding(.vertical, .padding)
        }
        .background(Color.grayMediumDark)
        .cornerRadius(
            .cornerRadiusMBContainer,
            corners: [.topLeft, .bottomLeft]
        )
    }
    
    private func buttonView(toolAction: CanvasTool?, index: Int) -> some View {
        var toolColor: Color {
            switch toolAction?.type {
                case .inkingTool: return toolAction?.selectedColorValue ?? Color.white
                case .splitTime: return .colorGreen
                default: return .white
            }
        }
        
        return Button {
            toolToAdd = toolAction ?? .init(type: .inkingTool, tool: PKInkingTool(ink: .init(.pen), width: Constants.pencilMinSize), values: [Color.white], sizes: Constants.pencilSizes)
            selectedButtonIndex = index
        } label: {
            VStack {
                if let toolAction = toolAction {
                    if let icon = toolAction.iconStroke {
                        icon
                            .resizable()
                            .frame(
                                width: fixedWindowSize.proportionalWidth(with: .iconSize),
                                height: fixedWindowSize.proportionalHeight(with: .iconSize)
                            )
                            .foregroundColor(toolColor)
                    } else if let icon = toolAction.icon {
                        icon
                            .resizable()
                            .frame(
                                width: fixedWindowSize.proportionalWidth(with: .iconSize),
                                height: fixedWindowSize.proportionalHeight(with: .iconSize)
                            )
                            .foregroundColor(toolColor)
                    }
                } else {
                    Image.iconAdd
                        .resizable()
                        .frame(
                            width: fixedWindowSize.proportionalWidth(with: .iconSize),
                            height: fixedWindowSize.proportionalHeight(with: .iconSize)
                        )
                        .foregroundColor(Color.colorPrimary)
                }
            }
            .frame(
                width: fixedWindowSize.proportionalWidth(with: .componentSize),
                height: fixedWindowSize.proportionalHeight(with: .componentSize)
            )
            .background(
                Circle()
                    .foregroundColor(toolColor)
                    .overlay(
                        Circle().stroke(
                            selectedButtonIndex == index ? Color.colorPrimary : Color.colorBackgroundGray,
                            lineWidth: 2
                        )
                    )
            )
            .padding(.magicButtonPaddingVertical)
            .contextMenu {
                Button(String.delete) {
                    magicTools[index] = nil
                }
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentSize: CGFloat = 120
    static let iconSize: CGFloat = 40
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 8
    static let magicButtonPaddingVertical: CGFloat = 4
    static let magicButtonPaddingHorizontal: CGFloat = 2
    static let cornerRadiusMBContainer: CGFloat = 32
    static let widthToScreenRatio: CGFloat = 0.8
    static let heightToScreenRatio: CGFloat = 0.38
    static let spacing: CGFloat = 18
    static let barsWidthSize: CGFloat = 46
    static let barsHeightSize: CGFloat = 22
}

struct MagicButtonEditorView_Previews: PreviewProvider {
    static var previews: some View {
        MagicButtonEditorView(
            magicTools: .constant(
                [
                    .init(type: .inkingTool),
                    .init(type: .eraserTool),
                    nil,
                    .init(type: .splitTime),
                ]
            )
        )
        .preferredColorScheme(.dark)
    }
}
