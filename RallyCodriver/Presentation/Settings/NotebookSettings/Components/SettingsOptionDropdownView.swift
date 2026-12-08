// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SettingsOptionDropdownView<T>: View {
    struct Option: Identifiable, Hashable, Equatable {
        let id = UUID()
        var title: String
        var data: T

        static func == (lhs: SettingsOptionDropdownView<T>.Option, rhs: SettingsOptionDropdownView<T>.Option) -> Bool {
            lhs.id == rhs.id && lhs.title == rhs.title
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(id)
            hasher.combine(title)
        }
    }

    // MARK: - Public properties
    @Binding var showDropdown: Bool
    @Binding var optionSelected: Option
    var options: [Option]
    var componentHeight: CGFloat = 64

    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(zip(options.indices, options)), id: \.1) { index, item in
                Button {
                    showDropdown = false
                    optionSelected = item
                } label: {
                    Text(String(describing: item.title))
                        .font(.semibold14)
                        .foregroundColor(optionSelected.id == item.id ? .colorPrimary : .colorTextTabbar)
                        .frame(maxWidth: .infinity)
                        .padding(4)
                        .background(optionSelected.id == item.id ? Color.colorTextTabbar.opacity(0.14) : Color.clear)
                }
                .padding(.top, (index == 0 ? 16 : 4))
                .padding(.bottom, (index == options.count - 1 ? 8 : 0))
                .background(Color.colorBackgroundLightest)
                .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity)
        .background(Color.grayLight)
        .padding(.top, fixedWindowSize.proportionalHeight(with: componentHeight))
        .cornerRadius(.cornerRadius, corners: [.bottomLeft, .bottomRight])
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
}

struct SettingsOptionDropdownView_Previews: PreviewProvider {
    @State static private var showDropdown: Bool = true
    @State static private var selected: SettingsOptionDropdownView<Int>.Option = .init(title: "2",
                                                                                       data: 2)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    SettingsOptionDropdownView(
                        showDropdown: $showDropdown,
                        optionSelected: $selected,
                        options: [
                            .init(title: "1",
                                  data: 1),
                            .init(title: "2",
                                  data: 2),
                            .init(title: "3",
                                  data: 3),
                            .init(title: "4",
                                  data: 4),
                            .init(title: "5",
                                  data: 5),
                            .init(title: "6",
                                  data: 6)
                        ]
                    )
                }
                .padding(20)
                .background(Color.white)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
