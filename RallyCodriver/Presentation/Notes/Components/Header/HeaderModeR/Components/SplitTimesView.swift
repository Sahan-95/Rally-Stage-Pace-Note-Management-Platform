// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SplitTimeViewData {
    var splitNumber: Int?
    var splitTime: SplitTime?
    var targetSplitTime: SplitTime?
}

struct SplitTimesView: View {
    // MARK: - Public properties
    var splitTime: SplitTimeViewData?
    var finishTime: SplitTimeViewData?

    // MARK: - Private properties
    @State private var splitColor = Color.colorTextTabbar.opacity(0.5)
    @State private var finishSplitColor = Color.colorTextTabbar.opacity(0.5)
    
    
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

    private var dataFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .monoMedium16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .monoMedium20
            case iPadSizes.big.rawValue...:
                return .monoMedium24
            default:
                return .monoMedium20
        }
    }


    // MARK: - View body
    var body: some View {
        HStack(spacing: 0) {
            defaultTitleView(
                splitTitle(for: splitTime?.splitNumber)
            ) {
                textView(for: splitTime,
                         color: $splitColor)
            }
            .cornerRadius(.cornerRadius,
                          corners: [.topLeft, .bottomLeft])

            Rectangle()
                .frame(width: 1)
                .foregroundColor(.white)

            defaultTitleView(
                String.total
            ) {
                textView(for: finishTime,
                         color: $finishSplitColor)
            }
            .cornerRadius(.cornerRadius,
                          corners: [.topRight, .bottomRight])
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
    }

    private func defaultTitleView<Content: View>(_ title: String,
                                                 splitTextView: () -> Content) -> some View {
        VStack(alignment: .center, spacing: 0) {
            Text(title.uppercased())
                .font(titleFont)
                .lineLimit(1)
                .foregroundColor(Color.colorTextTabbar)
                .frame(maxWidth: .infinity)
                .padding(.vertical, .padding)

            splitTextView()
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
        .background(Color.grayLightest)
    }

    private func textView(for split: SplitTimeViewData?,
                          color: Binding<Color>) -> some View {
        let elapsedTime = calculatedTime(current: split?.splitTime?.time,
                                         target: split?.targetSplitTime?.time)
        let formattedTime = formattedTime(elapsedTime: elapsedTime,
                                          with: split?.targetSplitTime?.time != nil)
        
        return Text(formattedTime)
            .font(dataFont)
            .minimumScaleFactor(.minimumScaleFactor)
            .lineLimit(1)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
            .onChange(of: formattedTime, perform: { newValue in
                color.wrappedValue = colorBackground(for: newValue.splitToTimeInterval,
                                                     with: (newValue.contains("-")) || (newValue.contains("+")))

                if color.wrappedValue == Color.colorBlue {
                    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(800)) {
                        color.wrappedValue = Color.colorTextTabbar.opacity(0.5)
                    }
                }
            })
            .padding(.horizontal, 4)
            .background(color.wrappedValue)
    }

    private func splitTitle(for splitNumber: Int?) -> String {
        guard let splitNumber, splitNumber > 0 else { return String.split }
        return "\(String.split) \(splitNumber)"
    }

    // MARK: - Logic functions
    private func scaleFactor(current: Double?, target: Double?) -> CGFloat {
        if current != nil && target != nil {
            //return 1.0
            return 1.0
        } else {
            //return current == nil ? 1.0 : 2.0
            return 1.0
        }
    }

    private func calculatedTime(current: Double?, target: Double?) -> Double? {
        if let current {
            if let target {
                return current - target
            } else {
                return current
            }
        } else {
            return nil
        }
    }

    private func formattedTime(elapsedTime: Double?, with targetTime: Bool) -> String {
        guard let elapsedTime else { return Constants.emptyStartTime }

        if targetTime {
            return "\(symbol(for: elapsedTime))\(abs(elapsedTime).formattedSplitTime)"
        } else {
            return "\(elapsedTime.formattedTime)"
        }
    }

    private func symbol(for time: Double) -> String {
        time > 0.000 ? "+":"-"
    }

    private func colorBackground(for time: Double?,
                                 with targetTime: Bool) -> Color {
        if !targetTime || time == nil || time == 0  {
            return Color.colorBlue
        } else {
            return (time ?? 0.000) > 0.000 ? Color.colorRed: Color.colorGreen
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 2
    static let minimumScaleFactor: CGFloat = 0.75
}

struct SplitTimesView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                HStack(alignment: .center) {
                    SplitTimesView(
                        splitTime: .init(
                            splitNumber: 1,
                            splitTime: .init(timedDate: .now,
                                             time: 187.912),
                            targetSplitTime: .init(timedDate: .now,
                                                   time: 197.492)
                        ),
                        finishTime: .init(
                            splitTime: .init(timedDate: .now,
                                             time: 300.112),
                            targetSplitTime: .init(timedDate: .now,
                                                   time: 288.712)
                        )
                    )
                    .frame(width: proxy.size.proportionalWidth(with: 312),
                           height: proxy.size.proportionalHeight(with: 96))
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
