// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit


enum MagicButtonState {
    case selected
    case unselected
    case none
}

struct MagicButtonView: View {
    // MARK: - View properties
    @Binding var toolSelected: CanvasTool?

    // MARK: - Public properties
    var toolAction: CanvasTool
    var onActionPressed: ((_ tool: CanvasTool?) -> Void)?

    // MARK: - Private properties
    private var toolState: MagicButtonState {
        if let toolSelected {
            return toolAction.id == toolSelected.id ? .selected : .unselected
        } else {
            return .none
        }
    }

    private var toolColor: Color {
        switch toolAction.type {
            case .inkingTool: return toolAction.selectedColorValue ?? Color.white
            case .splitTime: return .colorGreen
            default: return .white
        }
    }

    // MARK: - View body
    var body: some View {
        VStack {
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
        }
        .frame(
            width: fixedWindowSize.proportionalWidth(with: .componentSize),
            height: fixedWindowSize.proportionalHeight(with: .componentSize)
        )
        .background(
            Circle()
                .foregroundColor(toolColor)
                .overlay(
                    Circle().stroke(Color.colorBackgroundGray,
                                    lineWidth: 2)
                )
        )
        .overlay{
            switch toolState {
                case .unselected: Circle().fill(Color.grayDark.opacity(0.7))
                default: EmptyView()
            }
        }
        .simultaneousGesture(
            TapGesture()
                .onEnded { _ in
                    if toolSelected == nil || toolSelected?.id == toolAction.id {
                        onActionPressed?(toolAction)
                    }
            }
        )
    }
}

private struct MagicButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 1 : 1)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentSize: CGFloat = 120
    static let iconSize: CGFloat = 40
}

struct MagicButtonView_Previews: PreviewProvider {
    @State private static var toolSelected: CanvasTool? = tool

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                MagicButtonView(toolSelected: $toolSelected,
                                toolAction: toolSelected!) { tool in

                }
            }
            .padding(.all, 80)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
