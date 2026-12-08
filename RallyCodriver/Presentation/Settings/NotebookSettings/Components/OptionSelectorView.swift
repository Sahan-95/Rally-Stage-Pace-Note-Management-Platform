// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct OptionSelectorView<T: Comparable>: View {
    struct Option {
        var title: String
        var data: T
        var isEnabled: Bool = true
    }

    // MARK: - Public properties
    @Binding var selectedOption: T
    var options: [Option]

    // MARK: - View body
    var body: some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { index in
                selectionView(option: options[index],
                              for: index)
            }
        }
        .cornerRadius(.cornerRadius)
    }
    
    // MARK: - Private views
    private func selectionView(option: Option,
                               for index: Int) -> some View {
        HStack(alignment: .center) {
            Text(option.title.uppercased())
                .font(.regular12)
                .foregroundColor(
                    foregroundTextColor(option.data == selectedOption,
                                        option.isEnabled)
                )
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .center)
        }
        .padding()
        .background(
            foregroundColor(option.data == selectedOption,
                            option.isEnabled)
        )
        .onTapGesture {
            if option.isEnabled {
                selectedOption = option.data
            }
        }
    }
    
    private func foregroundColor(_ isSelected: Bool, _ isEnabled: Bool) -> Color {
        (isEnabled && isSelected) ? Color.colorPrimary : Color.grayLight
    }
    
    private func foregroundTextColor(_ isSelected: Bool, _ isEnabled: Bool) -> Color {
        if isEnabled {
            return isSelected ? Color.white : Color.grayDarkest
        } else {
            return Color.grayDark
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
}

struct OptionSelectorView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            OptionSelectorView(
                selectedOption: .constant(PageCounterType.foward),
                options: [
                    OptionSelectorView.Option(
                        title: PageCounterType.foward.rawValue,
                        data: PageCounterType.foward
                    ),
                    OptionSelectorView.Option(
                        title: PageCounterType.backward.rawValue,
                        data: PageCounterType.backward
                    )
                ]
            )
            .frame(height: 72)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
