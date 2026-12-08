// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SOSButtonView: View {
    // MARK: - Public properties
    var onSOSPressed: (() -> ())? = nil
    
    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold20
            case iPadSizes.big.rawValue...:
                return .bold24
            default:
                return .bold20
        }
    }
    
    // MARK: - View body
    var body: some View {
        HStack(alignment: .center) {
            sosButton
        }
    }
    
    private var sosButton: some View {
        HStack(alignment: .center) {
            Button {
                onSOSPressed?()
            } label: {
                Text(String.sos)
                    .font(titleFont)
                    .foregroundColor(.white)
            }
        }
        .padding(.padding)
        .frame(
            width: fixedWindowSize.proportionalWidth(with: .containerWidth),
            height: fixedWindowSize.proportionalHeight(with: .containerHeight)
        )
        .background(Color.colorRed)
        .cornerRadius(.cornerRadius)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let containerWidth: CGFloat = 118
    static let containerHeight: CGFloat = 94
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 8
}

struct SOSButtonView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                SOSButtonView()
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
