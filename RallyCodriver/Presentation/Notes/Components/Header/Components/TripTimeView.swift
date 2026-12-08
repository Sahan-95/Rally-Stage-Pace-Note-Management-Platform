// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct TripTimeView: View {
    // MARK: - Public properties
    var title: String
    var data: Binding<String>
    var dataFont: Font? = nil
    var vSpacing: CGFloat? = 14
    var isTitlePositionLeft = false

    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold16
            case iPadSizes.big.rawValue...:
                return .bold18
            default:
                return .bold16
        }
    }

    private var defaultDataFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .monoMedium32
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .monoMedium34
            case iPadSizes.big.rawValue...:
                return .monoMedium36
            default:
                return .monoMedium34
        }
    }

    // MARK: - View body
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Text(title.uppercased())
                .font(titleFont)
                .foregroundColor(Color.colorTextTabbar)
                .frame(maxWidth: .infinity)

            Spacer()

            Text(data.wrappedValue)
                .font(dataFont ?? defaultDataFont)
                //.bold()
                .foregroundColor(.colorPrimary)
                .frame(maxWidth: .infinity)
                .minimumScaleFactor(.minimumScaleFactor)
                .padding(.horizontal, 4)
        }
        .padding(.vertical, vSpacing)
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
        .background(Color.grayLightest)
        .cornerRadius(.cornerRadius)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let minimumScaleFactor: CGFloat = 0.5
}

struct TripTimeView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                HStack(spacing: 0) {
                    TripTimeView(title: .time,
                                 data: .constant("13:54:25"))
                    
                    TripTimeView(title: .toFinish,
                                 data: .constant("-23.234 KM"),
                                 isTitlePositionLeft: true)
                    
                    TripTimeView(title: .total,
                                 data: .constant("0.000 KM"),
                                 isTitlePositionLeft: true)
                }
                .frame(height: proxy.size.proportionalHeight(with: 140))
            }
            .background(Color.grayMediumDark)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
