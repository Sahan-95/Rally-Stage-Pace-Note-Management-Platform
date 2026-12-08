// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct CreateYearFolderView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    var onConfirmCreate: ((String) -> Void)?

    // MARK: - Private properties
    @State private var selectedYear: Int = Calendar.current.component(
        .year,
        from: Date()
    )

    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: .padding) {
                Text(String.documentsModalFolderYearTitle)
                    .font(.bold22)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.top)
                    .padding(.horizontal)

                Picker("", selection: $selectedYear) {
                    ForEach(Constants.availableRallyYears, id: \.self) { year in
                        let isSelectedYear = selectedYear == year
                        Text(String(year))
                            .font(isSelectedYear ? .bold30 : .bold20)
                            .foregroundColor(isSelectedYear ? .colorPrimary : .colorTextTabbar)
                    }
                }
                .pickerStyle(WheelPickerStyle())
                .labelsHidden()
                .frame(width: .componentWidth)
                .background(Color.grayLightest)
                .cornerRadius(4)
                .shadow(color: Color.colorShadow, radius: 4)

                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: String.cancel)) {
                        popupIsPresented?.wrappedValue = false
                    }

                    ActionButton(data: .init(title: String.create)) {
                        onConfirmCreate?(String(selectedYear))
                        popupIsPresented?.wrappedValue = false
                    }
                    .disabled(String(selectedYear).isEmpty)
                }
            }
            .padding()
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
    static let componentWidth: CGFloat = 300
}

// MARK: - View Previews
struct CreateYearFolderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    CreateYearFolderView()
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .center)
            }
            .background(Color.colorBackgroundGrayLight)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
