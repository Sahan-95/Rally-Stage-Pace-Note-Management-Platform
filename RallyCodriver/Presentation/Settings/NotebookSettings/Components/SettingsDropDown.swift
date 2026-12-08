// Copyright ©2023 Rally Innovation. All rights reserved.

import SwiftUI
import PencilKit

struct SettingsDropDown: View {
    // MARK: - View objects
    @Environment(\.mainWindowSize) private var mainWindowSize

    // MARK: - Public properties
    @Binding var orientation: UIDeviceOrientation
    @Binding var showDropdown: Bool


    var valueSelected: ((String) -> Void)? = nil
    var values: [String]



    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(zip(values.indices, values)), id: \.0) { index, value in
                Button {
                    showDropdown = false
                    withAnimation {
//                        // Return updated tool value with 'Value' and 'Index' selected
//                        valueSelected?(values.copyUpdated(with: value, index: index))
                    }
                } label: {
                    valueLabel(value: value)
                }
                .padding(.top, (index == 0 ? 16 : 4))
            }
        }
        .frame(width: mainWindowSize.proportionalWidth(with: .componentSize))
        .background(Color.grayLight)
        .padding(.top, mainWindowSize.proportionalHeight(with: .componentSize))
        .cornerRadius(.cornerRadius, corners: [.bottomLeft, .bottomRight])
    }

    // MARK: - Private views
    private func valueLabel(value: String) -> some View {
        Text(value)
            .font(.regular22)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentSize: CGFloat = 94
    static let colorSize: CGFloat = 60
    static let lineSize: CGFloat = 60
    static let cornerRadius: CGFloat = 8
}

struct SettingsDropDown_Previews: PreviewProvider {
    private static var tool = CanvasTool(type: .inkingTool,
                                         tool: PKInkingTool(.pen,
                                                            color: Color.grayDarkest.uiColor(),
                                                            width: Constants.pencilMinSize),
                                         values: ["Color.grayDarkest, Color.green, Color.yellow, Color.red"],
                                         sizes: Constants.pencilSizes)

    @State static private var orientation = UIDeviceOrientation.portrait
    @State static private var showDropdown = true

    static var previews: some View {
        GeometryReader { geometryProxy in
            VStack {
                DropdownButton(orientation: $orientation,
                               showDropdown: $showDropdown,
                               tool: tool) { _ in

                }
                .environment(\.mainWindowSize, geometryProxy.size)
            }
            .padding(20)
            .background(Color.grayDark)
        }
    }
}
