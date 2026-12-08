// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct DropdownButton: View {
    // MARK: - View objects

    // MARK: - Public properties
    @Binding var orientation: UIDeviceOrientation
    @Binding var showDropdown: Bool
    var tool: CanvasTool
    var toolSelected: ((CanvasTool) -> Void)? = nil

    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(zip(tool.values.indices, tool.values)), id: \.0) { index, value in
                Button {
                    showDropdown = false
                    withAnimation {
                        // Return updated tool value with 'Value' and 'Index' selected
                        toolSelected?(tool.copyUpdated(with: value, index: index))
                    }
                } label: {
                    switch tool.type {
                        case .inkingTool:
                            colorCircle(color: (value as? Color) ?? Color.white).asAnyView

                        case .inkingCorrectorTool:
                            colorCircle(color: (value as? Color) ?? Color.white).asAnyView

                        case .eraserTool:
                            girthCircle(index: index).asAnyView

                        case .lineWidthTool:
                            girthRectangle(index: index).asAnyView

                        default: EmptyView()
                    }
                }
                .padding(.top, (index == 0 ? 16 : 4))
                .padding(.bottom, (index == tool.values.count - 1 ? 8 : 0))
            }
        }
        .frame(width: fixedWindowSize.proportionalWidth(with: .componentSize))
        .background(Color.grayLight)
        .padding(.top, fixedWindowSize.proportionalHeight(with: .componentSize))
        .cornerRadius(.cornerRadius, corners: [.bottomLeft, .bottomRight])
    }

    // MARK: - Private views
    private func colorCircle(color: Color) -> some View {
        Circle()
            .foregroundColor(color)
            .frame(
                width: fixedWindowSize.proportionalWidth(with: .colorSize),
                height: fixedWindowSize.proportionalHeight(with: .colorSize))
            .overlay(
                Circle()
                    .stroke(Color.colorTextPrimary,
                            lineWidth: 1)
            )
            .padding([.top, .bottom], 8)
    }

    private func girthCircle(index: Int) -> some View {
        let sizes: [CGFloat] = Constants.eraserWidthPickerSizes
        return Circle()
            .foregroundColor(tool.indexSizeSelectedValue == index ? .colorPrimary : .white)
            .frame(
                width: sizes[index],
                height: sizes[index])
            .overlay(
                Circle()
                    .stroke(Color.colorTextPrimary,
                            lineWidth: 1)
            )
            .padding([.top, .bottom], 8)
    }

    private func girthRectangle(index: Int, showSelected: Bool = true) -> some View {
        Rectangle()
            .foregroundColor((tool.indexSizeSelectedValue == index && showSelected) ? .colorPrimary : .black)
            .frame(
                width: fixedWindowSize.proportionalWidth(with: .lineSize),
                height: Constants.lineWidthPickerSizes[index])
            .padding([.top, .bottom], 8)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentSize: CGFloat = 94
    static let colorSize: CGFloat = 60
    static let lineSize: CGFloat = 60
    static let cornerRadius: CGFloat = 8
}

struct DropdownButton_Previews: PreviewProvider {
    @State static private var orientation = UIDeviceOrientation.portrait
    @State static private var showDropdown = true

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    DropdownButton(orientation: $orientation,
                                   showDropdown: $showDropdown,
                                   tool: tool) { _ in
                        
                    }
                }
                .padding(20)
                .background(Color.grayDark)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
