// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct LightsButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    @Binding var isSelected: Bool
    var mainWindowSize: CGSize

    private var foregroundColor: Color {
        isSelected ? Color.white : Color.colorTextPrimary
    }

    private var backgroundColor: Color {
        isSelected ? Color.colorPrimary : Color.white
    }

    private var strokeColor: Color {
        isSelected ? Color.colorPrimary : Color.colorBackgroundGray
    }

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundColor(foregroundColor)
            .frame(width: mainWindowSize.proportionalWidth(with: .widthSize),
                   height: mainWindowSize.proportionalHeight(with: .heightSize))
            .background(backgroundColor)
            .cornerRadius(.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: .cornerRadius)
                    .stroke(strokeColor, lineWidth: 2)
            )
            .opacity(configuration.isPressed && isEnabled ? 0.5 : 1)
    }
}

struct LightsButton: View {
    // MARK: - Private properties
    @Binding private var isLoading: Bool
    @Binding private var isOn: Bool
    private var action: (Bool) -> Void

    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold16
            case iPadSizes.big.rawValue...:
                return .bold18
            default:
                return .bold16
        }
    }

    // MARK: - Initializers
    init(isLoading: Binding<Bool> = .constant(false),
         isOn: Binding<Bool> = .constant(false),
         action: @escaping (Bool) -> Void) {
        self.action = action
        self._isOn = isOn
        self._isLoading = isLoading
    }

    // MARK: - View body
    var body: some View {
        Button(action: {
            dismissKeyboard()
            isOn.toggle()
            action(isOn)
        }, label: {
            VStack(spacing: -6) {
                Image.iconLights
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: fixedWindowSize.proportionalWidth(with: .iconWidth),
                           height: fixedWindowSize.proportionalHeight(with: .iconHeight))

                Text((isOn ? String.on : String.off).uppercased())
                    .font(titleFont)
            }
        })
        .buttonStyle(LightsButtonStyle(isSelected: $isOn, mainWindowSize: fixedWindowSize))
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let widthSize: CGFloat = 160
    static let heightSize: CGFloat = 88
    static let iconWidth: CGFloat = 95
    static let iconHeight: CGFloat = 33
    static let padding: CGFloat = 8
    static let cornerRadius: CGFloat = 8
}

// MARK: - View previews
struct LightsButton_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    LightsButton(isOn: .constant(true)) { _ in
                        print("Action button pressed!")
                    }
                    
                    LightsButton(isOn: .constant(false)) { _ in
                        print("Action button pressed!")
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
