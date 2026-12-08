// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct ModeSegmentedButtons<T: Comparable>: View {
    // MARK: - Models
    struct Option {
        let title: String
        var data: T
        var isEnabled: Bool
        var selectedColor: Color
    }

    // MARK: - Public properties
    @Binding var selectedOption: T
    var data: [Option]
    var cRadius: CGFloat = 0

    // MARK: - Private properties
    private func foregroundColor(for item: Option,
                                 _ isSelected: Bool,
                                 _ isEnabled: Bool) -> Color {
        (isEnabled && isSelected) ? item.selectedColor : .grayLight
    }

    private func foregroundTextColor(_ isSelected: Bool, _ isEnabled: Bool) -> Color {
        (isEnabled && isSelected) ? .white : .grayDark
    }

    // MARK: - View body
    var body: some View {
        let columns = Array(repeating: GridItem(spacing: 1), count: data.count)

        return LazyVGrid(columns: columns, spacing: 1.0) {
            ForEach(data.indices, id: \.self) { index in
                let item = data[index]

                Button(action: {
                    selectedOption = item.data
                }) {
                    content(for: item,
                            index: index)
                }
                .disabled(!item.isEnabled)
                .foregroundColor(foregroundColor(for: item,
                                                 item.data == selectedOption,
                                                 item.isEnabled))
                .overlay(
                    RoundedRectangle(cornerRadius: cRadius)
                        .stroke(foregroundColor(for: item,
                                                item.data == selectedOption,
                                                item.isEnabled),
                                lineWidth: 2)
                )
                .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeight))
                .background(foregroundColor(for: item,
                                            item.data == selectedOption,
                                            item.isEnabled))
                .cornerRadius(cRadius)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Private Views
    private func content(for item: Option, index: Int) -> some View {
        ZStack {
            Rectangle()
                .foregroundColor(foregroundColor(for: item,
                                                 item.data == selectedOption,
                                                 item.isEnabled))
                .cornerRadius(index == 0 ? cRadius : 0,
                              corners: [.topLeft, .bottomLeft])
                .cornerRadius(index == data.count - 1 ? cRadius : 0,
                              corners: [.topRight, .bottomRight])
            Text(item.title)
                .padding(.vertical, 10)
                .font(.bold24)
                .foregroundColor(foregroundTextColor(item.data == selectedOption,
                                                     item.isEnabled))
        }
        .opacity(item.isEnabled ? 1 : 0.6)
    }
}

private extension CGFloat {
    static let componentHeight: CGFloat = 104
}

struct ModeSegmentedButtons_Previews: PreviewProvider {
    static private let options: [ModeSegmentedButtons.Option] = [
        .init(title: NoteModeType.N.title,
              data: NoteModeType.N,
              isEnabled: true,
              selectedColor: NoteModeType.N.color),
        .init(title: NoteModeType.R.title,
              data: NoteModeType.R,
              isEnabled: true,
              selectedColor: NoteModeType.R.color)
    ]

    @State static private var selectedOption: NoteModeType = .N

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    ModeSegmentedButtons(selectedOption: $selectedOption,
                                         data: options,
                                         cRadius: 0)
                    Spacer()
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
