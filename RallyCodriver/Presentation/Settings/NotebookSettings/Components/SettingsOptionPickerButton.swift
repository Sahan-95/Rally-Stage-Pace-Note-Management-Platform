// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SettingsOptionPickerButton<T>: View {
    // MARK: - Public properties
    @Binding var selectedValue: SettingsOptionDropdownView<T>.Option
    var values: [SettingsOptionDropdownView<T>.Option]
    var isDropdownEnabled: Bool = true

    // MARK: - Private properties
    @State private var showDropdown: Bool = false

    private var canShowDropdown: Bool {
        isDropdownEnabled
    }

    // MARK: - View body
    var body: some View {
        Button {
        } label: {
            HStack(alignment: .center, spacing: 20) {
                Text(String(describing: selectedValue.title))
                    .font(.bold14)
                    .foregroundColor(.colorTextTabbar)

                Image.iconNavigationNext
                    .resizable()
                    .aspectRatio(1, contentMode: .fit)
                    .frame(width: fixedWindowSize.proportionalWidth(with: 30))
                    .rotationEffect(.degrees(showDropdown ? -90 : 90))
                    .padding(.bottom, showDropdown ? -6 : 6)
                    .animation(.linear, value: showDropdown)
            }
            .padding(.leading)
            .padding(.trailing, 8)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
        }
        .disabled(!isDropdownEnabled)
        .frame(
            height: fixedWindowSize.proportionalHeight(with: .componentSize)
        )
        .background(Color.colorBackgroundLightest)
        .cornerRadius(.cornerRadius)
        .overlay(alignment: .top) {
            if (canShowDropdown && showDropdown) {
                SettingsOptionDropdownView(
                    showDropdown: $showDropdown,
                    optionSelected: $selectedValue,
                    options: values,
                    componentHeight: .componentSize
                )
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.colorTextTabbar,
                        lineWidth: 1)
        }
        .simultaneousGesture(
            TapGesture().onEnded { _ in
                onActionShowDropdown()
            }
        )
    }

    private func onActionShowDropdown() {
        showDropdown.toggle()
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentSize: CGFloat = 64
    static let cornerRadius: CGFloat = 8
}

struct SettingsOptionPickerButton_Previews: PreviewProvider {
    @State static private var selectedLine: SettingsOptionDropdownView<Int>.Option = .init(title: "4", data: 4)
    @State static private var selectedAlignment: SettingsOptionDropdownView<Alignment>.Option = .init(title: "BOTTOM | RIGHT", data: Alignment.bottomTrailing)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                HStack(spacing: 40) {
                    SettingsOptionPickerButton(
                        selectedValue: $selectedLine,
                        values: [
                            .init(title: "1",
                                  data: 1),
                            .init(title: "2",
                                  data: 2),
                            .init(title: "3",
                                  data: 3),
                            .init(title: "4",
                                  data: 4),
                            .init(title: "5",
                                  data: 5)
                        ]
                    )
                    
                    SettingsOptionPickerButton(
                        selectedValue: $selectedAlignment,
                        values: [
                            .init(title: "BOTTOM | RIGHT",
                                  data: Alignment.bottomTrailing),
                            .init(title: "BOTTOM | LEFT",
                                  data: Alignment.bottomLeading),
                            .init(title: "TOP | RIGHT",
                                  data: Alignment.topTrailing),
                            .init(title: "TOP | LEFT",
                                  data: Alignment.topLeading)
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
