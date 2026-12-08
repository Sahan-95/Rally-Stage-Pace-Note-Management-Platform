// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import UIKit

struct NoteModeView: View {
    // MARK: - View objects
    
    // MARK: - Public properties
    var mode: NoteModeType = .N
    var preferredWidth: CGFloat? = nil
    var onModePressed: ((NoteModeType) -> ())? = nil

    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .semibold12
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .semibold14
            case iPadSizes.big.rawValue...:
                return .semibold18
            default:
                return .semibold14
        }
    }

    private var modeFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold70
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold76
            case iPadSizes.big.rawValue...:
                return .bold80
            default:
                return .bold76

        }
    }

    // MARK: - View body
    var body: some View {
        Button(action: {
            onModePressed?(mode)
        }, label: {
            VStack(alignment: .center,
                   spacing: .vSpacing) {
                Text(String.titleNoteMode)
                    .font(titleFont)
                    .foregroundColor(.white)
                Text(mode.title)
                    .font(modeFont)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
        })
        .frame(width: preferredWidth ?? fixedWindowSize.proportionalWidth(with: .widthSize),
               alignment: .top)
        .frame(maxHeight: .infinity)
        .background(mode.color)
        .cornerRadius(.radius, corners: [.bottomLeft, .bottomRight])
        .shadow(color: .colorShadow, radius: .radius, x: 0, y: 5)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let widthSize: CGFloat = 200
    static let radius: CGFloat = 4
    static let vSpacing: CGFloat = -12
}

struct NoteModeView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    VStack(spacing: 0) {
                        Rectangle()
                            .frame(height: 16)
                            .foregroundColor(.colorGreen)
                        NoteModeView(mode: .N)
                    }
                    .frame(height: geometryProxy.size.proportionalHeight(with: 176))
                    
                    VStack(spacing: 0) {
                        Rectangle()
                            .frame(height: 16)
                            .foregroundColor(.colorPrimary)
                        NoteModeView(mode: .R)
                    }
                    .frame(height: geometryProxy.size.proportionalHeight(with: 176))
                    .padding(.top, 100)
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
