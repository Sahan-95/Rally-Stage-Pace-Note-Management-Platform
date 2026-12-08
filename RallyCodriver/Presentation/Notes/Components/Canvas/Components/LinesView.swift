// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct LinesView: View {
    // MARK: - Public properties
    var lineHeigth: CGFloat
    var lineConfiguration: NoteLinesConfiguration

    private var indices: Array<Int> {
        Array(0..<lineConfiguration.lines)
    }

    private var linesPadding: CGFloat {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                18
            case iPadSizes.big.rawValue...:
                22
            default:
                18
        }
    }

    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            ForEach(indices, id: \.self) { index in
                if index > 0 {
                    Rectangle()
                        .fill(lineConfiguration.lineColor)
                        .frame(height: lineConfiguration.lineWidth)
                        .padding(.horizontal, linesPadding)
                }

                Rectangle()
                    .fill(lineColor(for: index))
                    .frame(height: lineHeigth - lineConfiguration.lineWidth)
            }
        }
        .background(lineConfiguration.pageBackgroundColor)
    }

    private func lineColor(for index: Int) -> Color {
        (index + 1) == lineConfiguration.selectedLine ? lineConfiguration.selectedColor : lineConfiguration.pageBackgroundColor
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let splitPadding: CGFloat = 32
}

struct LinesView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            LinesView(
                lineHeigth: 1620,
                lineConfiguration: NoteLinesConfiguration(
                    lines: 5,
                    lineWidth: 2,
                    lineColor: .grayMedium,
                    selectedColor: .grayLightest
                )
            )
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
