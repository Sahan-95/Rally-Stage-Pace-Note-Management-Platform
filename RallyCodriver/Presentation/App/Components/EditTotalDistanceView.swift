// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct EditTotalDistanceView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    // MARK: - Private properties
    private var state: HeaderNotesNState?
    private var units: String?
    @State private var textToEdit: String
    @State private var fieldError: String? = nil
    @State private var isEnabled: Bool = true
    
    // MARK: - Initializers
    init(
        state: HeaderNotesNState,
        units: String? = nil
    ) {
        self.state = state
        self.units = units
        _textToEdit = State(initialValue: self.state?.totalDistanceMoved ?? "")
    }

    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: .padding) {
                Text(String.totalTripDistance)
                .font(.bold22)
                .foregroundColor(.colorTextTabbar)
                .padding(.top)
                .padding(.horizontal)

                TextFieldView(
                    text: $textToEdit,
                    placeholder: self.units?.lowercased() ?? String.km,
                    fieldDescription: self.units?.uppercased(),
                    isFieldMandatory: false,
                    inputType: .numbersAndPunctuation,
                    fieldError: fieldError,
                    charactersLimit: Constants.charactersDistanceLimit
                )
                .frame(maxWidth: .infinity)
                .padding(.horizontal, .padding * 2)
                .onChange(of: textToEdit) { newValue in
                    if newValue.isNotEmpty && newValue.mapToDistance != nil {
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
                        let dvalue: Double = textToEdit.doubleValue ?? 0
                        self.state?.totalDistanceMoved = dvalue.formattedGPSDistanceWithoutUnits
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
struct EditTotalDistanceView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    EditTotalDistanceView(
                        state: HeaderNotesNState()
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
