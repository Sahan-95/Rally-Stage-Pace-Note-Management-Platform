// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct NameTemplateSettingsView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    // MARK: - Private properties
    private var state: SettingsState?
    @State private var textToEdit: String
    @State private var fieldError: String? = nil
    @State private var isEnabled: Bool = true
    
    // MARK: - Initializers
    init(
        state: SettingsState
    ) {
        self.state = state
        _textToEdit = State(initialValue: "")
    }

    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: .padding) {
                TextFieldView(
                    text: $textToEdit,
                    placeholder: .settingsNamePlaceholder,
                    fieldDescription: .settingsNamePlaceholder,
                    isFieldMandatory: true,
                    textAutocapitalization: .sentences,
                    fieldError: state?.settingsTemplateNameError,
                    charactersLimit: Constants.charactersFilenameLimit
                )
                .frame(maxWidth: .infinity)
                .padding(.top, .padding)
                .padding(.horizontal, .padding * 2)
                .onChange(of: textToEdit) { newValue in
                    if newValue.isNotEmpty && newValue.validate(with: String.regexTextString) {
                        fieldError = nil
                        isEnabled = true
                        return
                    }
                        
                    fieldError = .fieldErrorInvalidFormat
                    isEnabled = false
                }
                
                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: String.cancel)) {
                        popupIsPresented?.wrappedValue = false
                    }

                    ActionButton(data: .init(title: String.save)) {
                        self.state?.settingsTemplateTitle = textToEdit
                        self.state?.onSaveTemplateSettingsPressed()
                        popupIsPresented?.wrappedValue = false
                    }
                    .disabled(!isEnabled)
                }
            }
            .padding(.vertical)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
            .shadow(color: Color.colorShadow, radius: .cornerRadius)

            Spacer()
        }
        .padding(.horizontal)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 40
    static let componentArchiveWidth: CGFloat = 416
}

// MARK: - View Previews
struct NameTemplateSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    NameTemplateSettingsView(
                        state: .init(settingsType: .fromGlobal)
                    )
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
