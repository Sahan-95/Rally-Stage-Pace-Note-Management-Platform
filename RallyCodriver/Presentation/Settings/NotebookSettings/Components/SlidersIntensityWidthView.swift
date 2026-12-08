// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SlidersIntensityWidthView: View {
    enum SliderType {
        case opacity
        case width
        case intensityWidth
    }

    // MARK: - View objects
    var sliderType: SliderType = .intensityWidth
    var lineOpacity: Binding<CGFloat>?
    var lineWidth: Binding<CGFloat>?

    // MARK: - View body
    var body: some View {
        HStack(alignment: .center) {
            Text(String.width.uppercased())
                .font(.regular10)
                .foregroundColor(.colorTextPrimary)

            if let lineWidth {
                SliderView(
                    sliderValue: lineWidth,
                    range: .zeroToTenRange,
                    step: .singleStep
                )
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let horizontalSpace: CGFloat = 20
    static let singleStep: CGFloat = 1.0
}

private extension ClosedRange<CGFloat> {
    static let zeroToTenRange: ClosedRange<CGFloat> = 0.0...10.0
}

struct SlidersIntensityWidthView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(spacing: 80) {
                    SlidersIntensityWidthView(sliderType: .opacity,
                                              lineOpacity: .constant(0.5),
                                              lineWidth: .constant(2))

                    SlidersIntensityWidthView(sliderType: .width,
                                              lineOpacity: .constant(0.5),
                                              lineWidth: .constant(2))
                    
                    SlidersIntensityWidthView(lineOpacity: .constant(0.5),
                                              lineWidth: .constant(2))
                }
                .frame(maxWidth: geometryProxy.size.width / 2,
                       maxHeight: .infinity)
                .background(Color.colorBackgroundLightest)
                .previewDevice(PreviewDevice(rawValue: deviceName))
                .previewDisplayName(deviceName)
            }
        }
    }
}
