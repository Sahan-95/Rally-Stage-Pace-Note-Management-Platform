// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct SelectionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    @Binding var isSelected: Bool
    var mainWindowSize: CGSize
    
    private var backgroundColor: Color {
        isSelected ? Color.colorPrimary : Color.colorBackgroundGrayLight
    }

    private var strokeColor: Color {
        isSelected ? Color.colorPrimary : Color.colorBackgroundGray
    }

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .frame(width: mainWindowSize.proportionalWidth(with: .heightSize),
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

struct SelectionButton: View {
    // MARK: - Private properties
    @Binding private var isLoading: Bool
    @Binding private var isSelected: Bool
    private var action: (Bool) -> Void

    // MARK: - Initializers
    init(isLoading: Binding<Bool> = .constant(false),
         isSelected: Binding<Bool> = .constant(false),
         action: @escaping (Bool) -> Void) {
        self.action = action
        self._isSelected = isSelected
        self._isLoading = isLoading
    }

    // MARK: - View body
    var body: some View {
        Button(action: {
            dismissKeyboard()
            isSelected.toggle()
            action(isSelected)
        }, label: {
            HStack {
                Circle()
                    .padding(.padding)
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
            }
        })
        .buttonStyle(SelectionButtonStyle(isSelected: $isSelected, mainWindowSize: fixedWindowSize))
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 88
    static let padding: CGFloat = 10
    static let cornerRadius: CGFloat = 8
}

// MARK: - View previews
struct SelectionButton_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    SelectionButton(isSelected: .constant(true)) { _ in
                        print("Action button pressed!")
                    }
                    
                    SelectionButton(isSelected: .constant(false)) { _ in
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
