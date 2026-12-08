// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import UIKit

struct BirthDatePickerView: View {
    // MARK: - Public properties
    @Binding var selectedBirthDate: Date
    
    // MARK: - Private properties
    @State private var isDatePickerVisible = false
    
    // MARK: = View body
    var body: some View {
        TextFieldView(
            text: .constant(selectedBirthDate.formattedDateLocale),
            fieldDescription: .birthDate,
            isForPopUp: true
        )
        .highPriorityGesture(
            TapGesture().onEnded{
                isDatePickerVisible.toggle()
            }
        )
        .popup(isPresented: $isDatePickerVisible) {
            picker()
        }
    }
    
    // MARK: - Private views
    private func picker() -> some View {
        VStack {
            Text(String.birthDate)
                .font(.bold22)
                .foregroundColor(.colorTextTabbar)
                .padding()
                .padding(.horizontal)
            
            HStack {
                DatePicker(
                    selectedBirthDate.formattedDateLocale,
                    selection: $selectedBirthDate,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .accentColor(.grayDark)
                .datePickerStyle(WheelDatePickerStyle())
                .labelsHidden()
            }
            .background(Color.colorBackgroundGrayLight)
            
            ActionButton(data: .init(title: .done)) {
                isDatePickerVisible.toggle()
            }
            .padding()
        }
        .frame(width: fixedWindowSize.width / 2)
        .background(
            RoundedRectangle(cornerRadius: .cornerRadius)
                .fill(Color.white)
        )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 16
}

struct BirthDatePickerView_Previews: PreviewProvider {
    @State static private var selectedBirthDate: Date = .now
    
    static var previews: some View {
        BirthDatePickerView(selectedBirthDate: $selectedBirthDate)
    }
}
