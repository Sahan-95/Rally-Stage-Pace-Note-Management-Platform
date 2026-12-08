// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
import Combine

struct TextFieldView: View {
    // MARK: Public Properties
    var text: Binding<String> = .constant("")
    var placeholder: String = ""
    var fieldDescription: String? = nil
    var isFieldEnabled: Bool = true
    var isForPopUp: Bool = false
    var isFieldMandatory: Bool = false
    var textAlignment: TextAlignment = .leading
    var textAutocapitalization: TextInputAutocapitalization = .words
    var componentHeight: CGFloat = .fieldBigHeight
    var inputType: UIKeyboardType = .default
    var fieldError: String? = nil
    var charactersLimit: Int?
    
    // MARK: Private Properties
    @FocusState private var isFocused: Bool
    
    private var textFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold20
            case iPadSizes.big.rawValue...:
                return .bold22
            default:
                return .bold20
        }
    }
    
    private var fieldTextColor: Color {
        if fieldError != nil {
            return .colorRed
        } else {
            return .colorPrimary
        }
    }
    
    private var fieldColorStroke: Color {
        if fieldError != nil {
            return .colorRed
        } else {
            return isFocused ? .colorPrimary : .colorTextPrimary
        }
    }
    
    private var fieldStrokeSize: CGFloat {
        /*if !isFieldEnabled {
            return 0
        } else {
            return fieldError != nil ? 2 : 1
        }*/
        return fieldError != nil ? 2 : 1
    }
    
    private var opacity: Double {
        isFieldEnabled ? 1 : 0.85
    }
    
    // MARK: - View body
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TextField(placeholder, text: text)
                .textInputAutocapitalization(textAutocapitalization)
                .autocorrectionDisabled(true)
                .keyboardType(inputType)
                .multilineTextAlignment(textAlignment)
                .font(textFont)
                .foregroundColor(fieldTextColor)
                .lineLimit(1)
                .focused($isFocused)
                .padding(8)
                .padding(.trailing,
                         isFieldMandatory ? 4 : 0)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .background(Color.colorBackgroundLightest)
                .cornerRadius(.cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: .cornerRadius)
                        .stroke(
                            fieldColorStroke,
                            lineWidth: fieldStrokeSize
                        )
                        .animation(.easeInOut(duration: 0.5),
                                   value: isFocused)
                )
                .disabled(!isFieldEnabled)
                .opacity(isFieldEnabled ? 1 : 0.9)
                .onChange(of: text.wrappedValue) { newValue in
                    if let charactersLimit, newValue.count > charactersLimit {
                        text.wrappedValue = String(newValue.prefix(charactersLimit))
                    }
                }
                .onChange(of: isFocused) { newValue in
                    if isForPopUp {
                        isFocused = false
                    }
                }
            
            if isFieldMandatory {
                Text("*")
                    .font(textFont)
                    .foregroundColor(.colorTextPrimary)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                    .frame(maxHeight: .infinity,
                           alignment: .center)
            }
            
            if let fieldDescription, fieldDescription.isNotEmpty {
                Text(fieldDescription)
                    .font(.regular12)
                    .foregroundColor(.colorTextPrimary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
            }
            
            if let fieldError, fieldError.isNotEmpty {
                Text(fieldError)
                    .font(.regular10)
                    .foregroundColor(.colorRed)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 4)
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
        .frame(height: fixedWindowSize.proportionalHeight(with: componentHeight))
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let fieldBigHeight: CGFloat = 120
    static let cornerRadius: CGFloat = 8
}

// MARK: - View previews
struct TextFieldView_Previews: PreviewProvider {
    @State static private var textKm = ""
    
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(spacing: 80) {
                    TextFieldView(
                        placeholder: "File name",
                        fieldDescription: "FILE NAME",
                        isFieldEnabled: true
                    )
                    .frame(height: 80)
                    
                    TextFieldView(
                        text: .constant("Stage name large Stage"),
                        placeholder: "File name",
                        fieldDescription: "FILE NAME",
                        isFieldEnabled: true,
                        isFieldMandatory: true
                    )
                    .frame(height: 80)
                    .frame(maxWidth: 250)
                    
                    TextFieldView(
                        text: .constant("Driver name"),
                        placeholder: "File name",
                        isFieldEnabled: true,
                        textAlignment: .center,
                        fieldError: "Campo obligatorio"
                    )
                    .frame(height: 80)
                    
                    TextFieldView(
                        text: $textKm,
                        placeholder: "KM",
                        fieldDescription: "KM",
                        isFieldEnabled: true,
                        textAlignment: .center,
                        charactersLimit: 8
                    )
                    .frame(height: 80)
                    .frame(maxWidth: 150)
                    
                    Spacer()
                }
                .padding()
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
