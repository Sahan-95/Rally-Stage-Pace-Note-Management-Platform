// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SliderView: View {
    @Binding var sliderValue: CGFloat
    var range: ClosedRange<CGFloat> = 0...1
    var step: CGFloat = 0.1
    
    var body: some View {
        VStack {
            Slider(value: $sliderValue, in: range, step: step)
                .accentColor(.colorPrimary)
                .foregroundColor(.colorSecondary)
                .frame(width: fixedWindowSize.proportionalWidth(with: .componentWidth))
        }
    }
}

private extension CGFloat {
    static let componentWidth: CGFloat = 144
}

struct SliderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            SliderView(sliderValue: .constant(0.5))
                .previewDevice(PreviewDevice(rawValue: deviceName))
                .previewDisplayName(deviceName)
        }
    }
}
