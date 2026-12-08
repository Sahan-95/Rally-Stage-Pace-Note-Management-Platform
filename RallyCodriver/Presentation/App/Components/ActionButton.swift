// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View data
struct ActionButtonData {
    var title: String = ""
    var icon: Image? = nil
    var foreground: Color = .colorPrimary
    var background: Color = .white
    var squared: Bool = false
    var squaredSize: CGFloat? = .squaredDefaultSize
}

// MARK: - View style
struct ActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var data: ActionButtonData
    var mainWindowSize: CGSize

    func makeBody(configuration: Self.Configuration) -> some View {
        if data.squared {
            configuration.label
                .frame(
                    width: mainWindowSize.proportionalWidth(with: data.squaredSize ?? .squaredDefaultSize),
                    height: mainWindowSize.proportionalHeight(with: data.squaredSize ?? .squaredDefaultSize)
                )
                .foregroundColor(.colorPrimary)
                .background(isEnabled ? data.background : Color.colorBackgroundGrayLight)
                .cornerRadius(.cornerRadius).overlay(
                    RoundedRectangle(cornerRadius: .cornerRadius)
                        .stroke(Color.colorBackgroundGray, lineWidth: 1)
                )
                .opacity(!isEnabled || configuration.isPressed ? 0.5 : 1)
        } else {
            configuration.label
                .padding(.horizontal,
                         mainWindowSize.proportionalWidth(with: .horizontalPadding))
                .padding(.vertical,
                         mainWindowSize.proportionalHeight(with: .verticalPadding))
                .frame(height: mainWindowSize.proportionalHeight(with: .heightSize))
                .frame(alignment: .center)
                .foregroundColor(data.foreground)
                .background(isEnabled ? data.background : Color.colorBackgroundGrayLight)
                .cornerRadius(.cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: .cornerRadius)
                        .stroke(Color.colorBackgroundGray, lineWidth: 1)
                )
                .opacity(!isEnabled || configuration.isPressed ? 0.5 : 1)
        }
    }
}

struct ActionButton: View {
    // MARK: - Private properties
    @Binding private var isLoading: Bool
    private var data: ActionButtonData
    private var action: () -> Void
    private var viewHeight: CGFloat {
        fixedWindowSize.proportionalHeight(with: .heightSize)
    }

    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold18
            case iPadSizes.big.rawValue...:
                return .bold20
            default:
                return .bold18
        }
    }

    // MARK: - Initializers
    init(data: ActionButtonData,
         isLoading: Binding<Bool> = .constant(false),
         action: @escaping () -> Void) {
        self.data = data
        self.action = action
        self._isLoading = isLoading
    }

    // MARK: - View body
    var body: some View {
        Button(action: {
            if !isLoading {
                dismissKeyboard()
                action()
            }
        }, label: {
            HStack(alignment: .center,
                   spacing: fixedWindowSize.proportionalWidth(with: .horizontalPadding)) {
                if let icon = data.icon {
                    icon
                        .resizable()
                        .renderingMode(.template)
                        .foregroundColor(data.foreground)
                        .aspectRatio(contentMode: .fit)
                        .frame(height: fixedWindowSize.proportionalHeight(with: .iconHeight))
                }
                if !data.title.isEmpty {
                    Text(data.title)
                        .font(titleFont)
                        //.minimumScaleFactor(0.9)
                        .padding(.vertical, .verticalPadding)
                        .padding(.horizontal, .horizontalPadding)
                }
            }
            .padding(.componentPadding)
        })
        .buttonStyle(
            ActionButtonStyle(data: data, mainWindowSize: fixedWindowSize)
        )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 88
    static let iconHeight: CGFloat = 50
    static let itemSpacing: CGFloat = 20
    static let componentPadding: CGFloat = 8
    static let verticalPadding: CGFloat = 24
    static let horizontalPadding: CGFloat = 12
    static let squaredDefaultSize: CGFloat = 94
    static let cornerRadius: CGFloat = 8
}

// MARK: - View previews
struct ActionButton_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .center, spacing: 40) {
                    Group {
                        ActionButton(
                            data: ActionButtonData(
                                title: .titleFolder.uppercased(),
                                icon: Image.iconfolder
                            )
                        ) {
                            print("Action button pressed!")
                        }

                        ActionButton(
                            data: ActionButtonData(
                                title: .titleTimeCard.uppercased()
                            )
                        ) {
                            print("Action button pressed!")
                        }

                        ActionButton(
                            data: ActionButtonData(
                                title: .done.uppercased()
                            )
                        ) {
                            print("Action button pressed!")
                        }

                        ActionButton(
                            data: ActionButtonData(
                                title: .titleNewDocument.uppercased(),
                                icon: Image.iconMore
                            )
                        ) {
                            print("Action button pressed!")
                        }

                        ActionButton(
                            data: ActionButtonData(
                                title: .newSettings.uppercased(),
                                icon: Image.iconMore
                            )
                        ) {
                            print("Action button pressed!")
                        }
                    }

                    Group {
                        ActionButton(
                            data: ActionButtonData(
                                title: .titleCoverCreateDocument.uppercased()
                            )
                        ) {
                            print("Action button pressed!")
                        }
                        .disabled(true)

                        ActionButton(
                            data: ActionButtonData(
                                title: .actionAddStage.uppercased(),
                                icon: Image.iconMore
                            )
                        ) {
                            print("Action button pressed!")
                        }
                        .disabled(true)

                        ActionButton(
                            data: ActionButtonData(
                                icon: Image.iconSettings,
                                foreground: .white,
                                background: .grayDark,
                                squared: true
                            )
                        ) {
                            print("Action button pressed!")
                        }

                        ActionButton(
                            data: ActionButtonData(
                                icon: Image.iconTabbarHome,
                                foreground: .grayDarkest,
                                squared: true
                            )
                        ) {
                            print("Action button pressed!")
                        }

                        ActionButton(
                            data: ActionButtonData(
                                icon: Image.iconNotesTrash,
                                foreground: .colorRed,
                                squared: true
                            )
                        ) {
                            print("Action button pressed!")
                        }
                        .disabled(true)

                        ActionButton(
                            data: .init(
                                icon: .iconMore,
                                squared: true
                            )
                        ) {

                        }
                    }
                }
                .padding()
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
