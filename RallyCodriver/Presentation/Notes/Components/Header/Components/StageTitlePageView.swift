// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct StageTitlePageView: View {
    // MARK: - Public properties
    var currentStage: String
    var name: String
    @Binding var description: String

    // MARK: - Private properties
    private var titleNumFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold20
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold24
            case iPadSizes.big.rawValue...:
                return .bold26
            default:
                return .bold24
        }
    }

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

    private var descriptionFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold16
            case iPadSizes.big.rawValue...:
                return .bold20
            default:
                return .bold16
        }
    }

    // MARK: - View body
    var body: some View {
        HStack {
            titleView
            Spacer()
            detailView
        }
        .padding(.all, .padding)
        .background(Color.grayLightest)
        .cornerRadius(.cornerRadius)
        .frame(height: fixedWindowSize.proportionalHeight(with: .heightSize))
        .frame(maxWidth: .infinity)
    }

    private var titleView: some View {
        Text(currentStage)
            .font(titleNumFont)
            .lineLimit(1)
            .foregroundColor(.colorPrimary)
    }

    private var detailView: some View {
        VStack(alignment: .trailing) {
            Text(name)
                .font(titleFont)
                .lineLimit(1)
                .minimumScaleFactor(.minimumScaleFactor)
                .foregroundColor(.colorPrimary)
            Text(description)
                .font(descriptionFont)
                .foregroundColor(Color.colorTextTabbar)
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let widthSize: CGFloat = 440
    static let heightSize: CGFloat = 95
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 4
    static let minimumScaleFactor: CGFloat = 0.8
}

struct StageTitlePageView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                StageTitlePageView(
                    currentStage: "SSS1/5/6",
                    name: "DAY 1",
                    description: .constant("23.234 Km")
                )
                .frame(width: geometryProxy.size.proportionalWidth(with: 578),
                       height: geometryProxy.size.proportionalHeight(with: 95))
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
