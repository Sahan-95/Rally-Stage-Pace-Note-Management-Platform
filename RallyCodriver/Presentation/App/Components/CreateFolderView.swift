// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct CreateFolderView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    // MARK: - Public properties
    var onConfirm: ((String) -> Void)?

    // MARK: - Private properties
    @State private var folderName: String = ""
    @State private var fieldError: String? = nil
    @State private var isEnabled: Bool = true
    
    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: .padding) {
                Image.iconDocumentsFolder
                    .padding(.vertical)

                TextFieldView(
                    text: $folderName,
                    placeholder: String.documentsModalFolderCreateTitle,
                    fieldDescription: String.documentsModalFolderCreateField,
                    isFieldMandatory: true,
                    fieldError: fieldError,
                    charactersLimit: Constants.charactersFolderLimit
                )
                .frame(maxWidth: .infinity)
                .padding(.horizontal, .padding * 2)
                .onChange(of: folderName) { newValue in
                    guard newValue.isNotEmpty,
                          !newValue.validate(with: .regexFolderName) else {
                        fieldError = nil
                        isEnabled = true
                        return
                    }
                    
                    fieldError = .fieldErrorInvalidFormat
                    isEnabled = false
                }
                
                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: .cancel.uppercased())) {
                        popupIsPresented?.wrappedValue = false
                    }

                    ActionButton(data: .init(title: .create.uppercased())) {
                        onConfirm?(folderName)
                        popupIsPresented?.wrappedValue = false
                    }
                    .disabled(folderName.isEmpty || !isEnabled)
                }
            }
            .padding(.vertical)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
            .shadow(color: Color.colorShadow, radius: .cornerRadius)

            Spacer()
        }
        .padding(.horizontal, .padding)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 40
}

// MARK: - View Previews
struct CreateFolderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    CreateFolderView()
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .center)
            }
            .background(Color.colorBackgroundGrayLight.opacity(0.85))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
