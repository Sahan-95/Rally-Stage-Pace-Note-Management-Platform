// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct GlobalSettingsButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .background(Color.white.opacity(isEnabled ? 1 : 0.3))
            .cornerRadius(.cornerRadius)
            .opacity(configuration.isPressed ? 0.5 : 1)
            .shadow(color: .colorShadow, radius: 4)
    }
}

struct GlobalSettingsButton: View {
    // MARK: - Private properties
    @Binding private var isLoading: Bool
    private var isSelected: Bool
    private var type: GlobalSettingsOptions
    private var action: (GlobalSettingsOptions) -> Void
    
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold20
            case iPadSizes.big.rawValue...:
                return .bold22
            default:
                return .bold20
        }
    }
    
    // MARK: - Initializers
    init(isLoading: Binding<Bool> = .constant(false),
         isSelected: Bool = false,
         type: GlobalSettingsOptions,
         action: @escaping (GlobalSettingsOptions) -> Void) {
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
            Text(type.toString)
                .font(titleFont)
                .foregroundColor(.colorTextTabbar)
                .lineLimit(1)
                .padding(.horizontal, fixedWindowSize.proportionalWidth(with: .padding))
                .frame(height: fixedWindowSize.proportionalHeight(with: .heightSize))
                .frame(maxWidth: .infinity,
                       alignment: .leading)
        })
        .buttonStyle(GlobalSettingsButtonStyle())
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 104
    static let padding: CGFloat = 56
    static let cornerRadius: CGFloat = 8
}

struct ActionGlobalSettings_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            VStack(alignment: .center,
                   spacing: 40) {
                GlobalSettingsButton(isSelected: true,
                                     type: .appSettings) { _ in
                    print("Action button pressed!")
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
