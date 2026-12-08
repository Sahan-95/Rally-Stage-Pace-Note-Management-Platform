// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct TimedTimeView: View {

    // MARK: - Public properties
    var startTime: String?
    var chronometerTime: Binding<String>

    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold12
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold14
            case iPadSizes.big.rawValue...:
                return .bold16
            default:
                return .bold14
        }
    }

    private var titleTimeFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .monoMedium22
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .monoMedium26
            case iPadSizes.big.rawValue...:
                return .monoMedium30
            default:
                return .monoMedium26
        }
    }

    private var timedTimeFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .monoMedium26
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .monoMedium28
            case iPadSizes.big.rawValue...:
                return .monoMedium34
            default:
                return .monoMedium28
        }
    }

    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            titleView(startTime ?? Constants.emptyStartTimeSeconds)
                .cornerRadius(.cornerRadius,
                              corners: [.topLeft, .topRight])

            Rectangle()
                .frame(height: 1)
                .foregroundColor(.grayDark)

            timeView(chronometerTime.wrappedValue)
                .cornerRadius(.cornerRadius,
                              corners: [.bottomLeft, .bottomRight])
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
    }

    private func titleView(_ data: String) -> some View {
        HStack(alignment: .center, spacing: 0) {
            Text(String.ssStartTime)
                .font(titleFont)
                .foregroundColor(.grayDarkest)
                .minimumScaleFactor(.minimumScaleFactor)
                .lineLimit(2)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .center)

            Text(data)
                .font(titleTimeFont)
                .foregroundColor(.black)
                .minimumScaleFactor(.minimumScaleFactor)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .center)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .center)
        .background(Color.grayLightest)
    }

    private func timeView(_ data: String) -> some View {
        VStack(alignment: .center, spacing: 0) {
            Text(data)
                .font(timedTimeFont)
                .foregroundColor(.black)
                .minimumScaleFactor(.minimumScaleFactor)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
        .background(Color.grayLightest)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 2
    static let minimumScaleFactor: CGFloat = 0.8
}

struct TimedTimeView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                HStack(alignment: .center) {
                    TimedTimeView(startTime: "12:05",
                                  chronometerTime: .constant("00h:00:00.0")
                    )
                    .frame(width: proxy.size.proportionalWidth(with: 312),
                           height: proxy.size.proportionalHeight(with: 136))
                }
                .frame(maxWidth: .infinity,
                       alignment: .center)
            }
            .background(Color.grayMediumDark)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
