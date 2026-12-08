// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct EditButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var mainWindowSize: CGSize

    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .padding(6)
            .background(Color.colorPrimary)
            .cornerRadius(.cornerRadius)
            .opacity(configuration.isPressed && isEnabled ? 0.5 : 1)
    }
}

struct EditButton: View {
    // MARK: - Private properties
    @Binding private var isLoading: Bool
    @Binding private var isEditing: Bool
    private var action: (Bool) -> Void
    
    // MARK: - Initializers
    init(isLoading: Binding<Bool> = .constant(false),
         isEditing: Binding<Bool> = .constant(false),
         action: @escaping (Bool) -> Void) {
        self._isLoading = isLoading
        self._isEditing = isEditing
        self.action = action
    }
    
    // MARK: - View body
    var body: some View {
        Button(action: {
            dismissKeyboard()
            isEditing.toggle()
            action(isEditing)
        }, label: {
            (isEditing ? Image.iconClose : Image.iconEdit)
                .resizable()
                .renderingMode(.template)
                .foregroundColor(.white)
                .scaledToFit()
                .frame(
                    width: fixedWindowSize.proportionalWidth(with: .iconSize),
                    height: fixedWindowSize.proportionalHeight(with: .iconSize)
                )
        })
        .buttonStyle(EditButtonStyle(mainWindowSize: fixedWindowSize))
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 4
    static let iconSize: CGFloat = 42
}

// MARK: - View previews
struct EditButton_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { geometryProxy in
            VStack(alignment: .leading) {
                EditButton(isEditing: .constant(true)) { _ in
                    print("Action button pressed!")
                }
                
                EditButton(isEditing: .constant(false)) { _ in
                    print("Action button pressed!")
                }
            }
            .padding()
        }
    }
}
