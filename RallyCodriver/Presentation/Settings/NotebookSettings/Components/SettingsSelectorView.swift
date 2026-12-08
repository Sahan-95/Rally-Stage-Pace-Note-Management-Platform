// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SettingsSelectorView<T: Comparable>: View {
    // MARK: Private Properties
    var title: String
    var selectedOption: Binding<T>
    var options: [OptionSelectorView<T>.Option]

    // MARK: - View body
    var body: some View {
        HStack {
            if title.isNotEmpty {
                Text(title)
                    .font(.bold14)
                    .foregroundColor(.colorTextPrimary)
                    .padding(.trailing)
                
                Spacer()
            }

            OptionSelectorView(
                selectedOption: selectedOption,
                options: options
            )
            .frame(width:fixedWindowSize.proportionalWidth(with: .componentWidth))
            .frame(maxHeight: fixedWindowSize.proportionalHeight(with: .componentHeight))
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 72
    static let componentWidth: CGFloat = 464
}

struct SettingsSelectorView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(spacing: 0) {
                    SettingsSelectorView(
                        title: .orientation,
                        selectedOption: .constant(SimpleOrientation.portrait),
                        options: [
                            .init(title: .portrait,
                                  data: .portrait),
                            .init(title: .landscape,
                                  data: .landscape)
                        ]
                    )
                }
                .background(Color.colorBackgroundLightest)
                .previewDevice(PreviewDevice(rawValue: deviceName))
                .previewDisplayName(deviceName)
            }
        }
    }
}
