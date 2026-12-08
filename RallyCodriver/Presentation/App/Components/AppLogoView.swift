// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct AppLogoView: View {
    // MARK: - View body
    var body: some View {
        HStack(alignment: .center) {
            Image.imageLogoColor
                .resizable()
                .frame(
                    width: fixedWindowSize.proportionalWidth(with: .logoWidth),
                    height: fixedWindowSize.proportionalHeight(with: .logoHeight)
                )
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let logoWidth: CGFloat = 208
    static let logoHeight: CGFloat = 88
}

struct AppLogoView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                AppLogoView()
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
