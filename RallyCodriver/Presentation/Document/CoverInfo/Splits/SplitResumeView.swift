// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SplitResumeView: View {
    // MARK: - Private properties
    @State private var showEditFinishTimeTextView = false

    // MARK: - Public properties
    var split: SplitsToCompare?
    var splitRunDate: Date
    var splitFinishTime: Double?
    var splits: [SplitToCompare]
    var isDeleteSplitAvailable: Bool
    var isUnselectSplitTimesAvailable: Bool
    var onDeleteSplitTimes: ((SplitsToCompare?) -> Void)?
    var onUnselectSplitTimes: (() -> Void)?
    var onEditSplitFinishTime: ((SplitsToCompare?, Double) -> Void)?
    
    private var dateTextFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold20
            case iPadSizes.big.rawValue...:
                return .bold22
            default:
                return .bold22
        }
    }

    private var timeTextFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .regular16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .regular20
            case iPadSizes.big.rawValue...:
                return .regular22
            default:
                return .regular20
        }
    }
    
    // MARK: - View body
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .center, spacing: .hSmallPadding) {
                timeViewCell(
                    title: .runDate,
                    date: splitRunDate.formattedDate,
                    time: splitRunDate.formattedTime
                )
                .frame(maxWidth: .infinity)

                timeViewCell(
                    title: .finishTime,
                    time: splitFinishTime?.formattedSplitTime ?? Constants.emptyStartTimeSeconds
                )
                .frame(width: fixedWindowSize.proportionalWidth(with: 280))
                
                HStack(spacing: 0) {
                    ForEach(splits) { split in
                        timeViewCell(
                            title: String.init(format: .splitNumber,
                                               "\(split.number)"),
                            time: split.time?.formattedSplitTime ?? Constants.emptyStartTimeSeconds
                        )
                        .frame(width: fixedWindowSize.proportionalWidth(with: 280))
                    }
                }
                .background {
                    RoundedRectangle(cornerRadius: .cornerRadius)
                        .foregroundColor(Color.grayDarkest)
                }
            }
            .padding(.horizontal, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .contextMenu {
            Button(role: .destructive) {
                showEditFinishTimeTextView.toggle()
            } label: {
                Label(String.editFinishTime,
                      systemImage: "pencil")
            }
            if isDeleteSplitAvailable {
                Button(role: .destructive) {
                    onDeleteSplitTimes?(split)
                } label: {
                    Label(String.delete,
                          systemImage: "trash")
                }
            }
            if isUnselectSplitTimesAvailable {
                Button(role: .destructive) {
                    onUnselectSplitTimes?()
                } label: {
                    Label(String.notCompareTime,
                          systemImage: "cancel")
                }
            }
        }
        .popup(isPresented: $showEditFinishTimeTextView) {
            EditFinishTimeView (finishTime: splitFinishTime ?? 0.0) { finishTime in
                onEditSplitFinishTime?(split, finishTime)
            }
        }
    }

    private func timeViewCell(
        title: String,
        date: String = "",
        time: String = ""
    ) -> some View {
        VStack(alignment: .center, spacing: 0) {
            Text(title.uppercased())
                .font(.regular14)
                .foregroundColor(.white)
                .lineLimit(1)
                .padding(.vertical, .vPadding)

            HStack(spacing: .hSmallPadding) {
                Text(date)
                    .font(dateTextFont)
                    .foregroundColor(.colorPrimary)
                    .lineLimit(1)

                Text(time)
                    .font(timeTextFont)
                    .foregroundColor(.colorPrimary)
                    .lineLimit(1)
            }
            .padding(.horizontal, .hPadding)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .center)
            .background {
                RoundedRectangle(cornerRadius: .cornerRadius)
                    .foregroundColor(Color.white)
                    .padding(1)
            }
        }
        .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeight),
               alignment: .top)
        .background(Color.grayDarkest)
        .cornerRadius(.cornerRadius)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 150
    static let leadingSpaceWidth: CGFloat = 80
    static let cornerRadius: CGFloat = 8
    static let hPadding: CGFloat = 10
    static let hSmallPadding: CGFloat = 8
    static let vPadding: CGFloat = 4
}

// MARK: - View previews
struct SplitResumeView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    SplitResumeView(
                        split: nil,
                        splitRunDate: .now,
                        splitFinishTime: 876.12,
                        splits: [
                            .init(number: 1,
                                  time: 123.122),
                            .init(number: 2,
                                  time: 213.211),
                            .init(number: 3,
                                  time: 240.992),
                            .init(number: 4,
                                  time: 279.982),
                            .init(number: 5,
                                  time: 310.672),
                            .init(number: 6,
                                  time: 350.432)
                        ],
                        isDeleteSplitAvailable: true,
                        isUnselectSplitTimesAvailable: false
                    )

                    SplitResumeView(
                        split: nil,
                        splitRunDate: .now,
                        splitFinishTime: nil,
                        splits: [
                            .init(number: 1,
                                  time: 123.122),
                            .init(number: 2,
                                  time: 213.211),
                            .init(number: 3,
                                  time: nil),
                            .init(number: 4,
                                  time: nil),
                            .init(number: 5,
                                  time: nil),
                            .init(number: 6,
                                  time: nil)
                        ],
                        isDeleteSplitAvailable: true,
                        isUnselectSplitTimesAvailable: true
                    )
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
