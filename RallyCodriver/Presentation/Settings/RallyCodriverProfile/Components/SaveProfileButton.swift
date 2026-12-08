// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct SaveProfileButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled

    private var mainWindowSize: CGSize {
        UIScreen.main.bounds.size
    }
    
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .frame(height: mainWindowSize.proportionalHeight(with: .heightSize),
                   alignment: .center)
            .padding(.horizontal)
            .background(Color.colorGreen.opacity(isEnabled ? 1 : 0.3))
            .cornerRadius(.cornerRadius)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

struct SaveProfileButton: View {
    // MARK: - Private properties
    @Binding private var isLoading: Bool
    private var action: () -> Void

    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold22
            case iPadSizes.big.rawValue...:
                return .bold24
            default:
                return .bold22
        }
    }

    // MARK: - Initializers
    init(isLoading: Binding<Bool> = .constant(false),
         action: @escaping () -> Void) {
        self.action = action
        self._isLoading = isLoading
    }

    // MARK: - View body
    var body: some View {
        Button(action: {
            dismissKeyboard()
            action()
        }, label: {
            ZStack(alignment: .trailing) {
                Text(String.actionSaveProfile.uppercased())
                    .lineLimit(2)
                    .font(titleFont)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
            }
        })
        .buttonStyle(SaveProfileButtonStyle())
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
struct SaveProfileButton_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .center, spacing: 40) {
                    SaveProfileButton() {
                        print("Action button pressed!")
                    }

                    SaveProfileButton() {
                        print("Action button pressed!")
                    }
                    .disabled(true)
                }
                .padding()
                .background(Color.colorBackgroundGrayLight)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
