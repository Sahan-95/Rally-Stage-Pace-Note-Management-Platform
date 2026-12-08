// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct StageTypeButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var isSelected: Bool

    private var backgroundColor: Color {
        isSelected ? Color.colorPrimary : Color.white
    }

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundColor(isSelected ? .white : .colorTextPrimary)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
            .background(backgroundColor)
            .opacity(configuration.isPressed && isEnabled ? 0.5 : 1)
            .cornerRadius(.cornerRadius)
    }
}

struct StageTypeButton: View {
    // MARK: - Private properties
    @Binding private var isLoading: Bool
    private var isSelected: Bool
    private var type: StageType
    private var action: (StageType) -> Void

    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold16
            case iPadSizes.big.rawValue...:
                return .bold20
            default:
                return .bold16
        }
    }

    // MARK: - Initializers
    init(isLoading: Binding<Bool> = .constant(false),
         isSelected: Bool = false,
         type: StageType,
         action: @escaping (StageType) -> Void) {
        self.type = type
        self.action = action
        self.isSelected = isSelected
        self._isLoading = isLoading
    }

    // MARK: - View body
    var body: some View {
        Button(action: {
            dismissKeyboard()
            action(type)
        }, label: {
            HStack {
                Text(type.toString.uppercased())
                    .lineLimit(2)
                    .font(titleFont)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
            }
        })
        .buttonStyle(StageTypeButtonStyle(isSelected: isSelected))
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 110
    static let iconWidth: CGFloat = 36
    static let iconHeight: CGFloat = 44
    static let cornerRadius: CGFloat = 8
}

// MARK: - View previews
struct StageTypeButton_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    StageTypeButton(isSelected: true,
                                    type: .specialStage) { _ in
                        print("Action button pressed!")
                    }
                                    .disabled(true)
                                    .padding(12)
                                    .frame(height: geometryProxy.size.proportionalHeight(with: 120))
                                    .frame(maxWidth: geometryProxy.size.proportionalWidth(with: 440))

                    HStack {
                        StageTypeButton(type: .specialStage) { _ in
                            print("Action button pressed!")
                        }

                        StageTypeButton(type: .shakedown) { _ in
                            print("Action button pressed!")
                        }

                        StageTypeButton(type: .test) { _ in
                            print("Action button pressed!")
                        }

                        StageTypeButton(type: .notebook) { _ in
                            print("Action button pressed!")
                        }
                    }
                    .padding(12)
                    .frame(height: geometryProxy.size.proportionalHeight(with: 120))
                    .background(Color.grayDark)
                }
                .frame(maxWidth: .infinity)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
