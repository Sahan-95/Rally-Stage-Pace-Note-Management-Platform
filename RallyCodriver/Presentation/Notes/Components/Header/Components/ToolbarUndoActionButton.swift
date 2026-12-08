// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct ToolbarUndoActionButton: View {
    // MARK: - Public properties
    var toolAction: ToolbarAction
    var currentCanvasTool: CanvasTool? = nil
    var backgroundDefaultColor: Color = .white
    var backgroundSelectedColor: Color = .colorPrimary
    var isEnabled: Bool = false
    var action: ((ToolbarAction) -> Void)? = nil

    // MARK: - Private properties
    private var foregroundColor: Color {
        .colorTextTabbar
    }

    private var backgroundColor: Color {
        isEnabled ? .white : backgroundDefaultColor
    }

    // MARK: - View body
    var body: some View {
        Button {
            if isEnabled {
                action?(toolAction)
            }
        } label: {
            VStack(spacing: 0) {
                switch toolAction.type {
                    default:
                        defaultIconView
                            .padding(.iconPadding)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(
            maxHeight: fixedWindowSize.proportionalHeight(with: .heightSize)
        )
        .background(backgroundColor)
        .cornerRadius(.cornerRadius)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
    }

    private var defaultIconView: some View {
        if let icon = toolAction.icon {
            return icon
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .foregroundColor(foregroundColor)
                .frame(
                    minWidth: fixedWindowSize.proportionalWidth(with: .iconWidth),
                    minHeight: fixedWindowSize.proportionalHeight(with: .iconHeight)
                )
                .asAnyView
        } else {
            return EmptyView()
                .foregroundColor(foregroundColor)
                .frame(
                    minWidth: fixedWindowSize.proportionalWidth(with: .iconWidth),
                    minHeight: fixedWindowSize.proportionalHeight(with: .iconHeight)
                )
                .asAnyView
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 94
    static let widthSize: CGFloat = 94
    static let iconHeight: CGFloat = 50
    static let iconWidth: CGFloat = 50
    static let cornerRadius: CGFloat = 8
    static let iconPadding: CGFloat = 10
}

struct ToolbarUndoActionButton_Previews: PreviewProvider {
    static var previews: some View {
        HStack(alignment: .center) {
            ToolbarUndoActionButton(
                toolAction: ToolbarAction(type: .redo),
                isEnabled: false
            )

            ToolbarActionButton(
                toolAction: ToolbarAction(type: .undo)
            )
        }
        .padding(.iconPadding)
    }
}
