// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SplitsSelectorView: View {
    // MARK: - Public properties
    private var state: CoverState
    private var splitsData: [SplitsToCompare]
    private var onSplitCancel: (() -> Void)?
    private var onSplitSelected: ((SplitsToCompare?) -> Void)?

    // MARK: - Private properties
    @State private var showEditFinishTimeTextView = false
    @Binding private var selected: SplitsToCompare?

    init(
        state: CoverState,
        splitsData: [SplitsToCompare],
        selected: Binding<SplitsToCompare?>,
        onSplitCancel: (() -> Void)? = nil,
        onSplitSelected: ((SplitsToCompare?) -> Void)? = nil
    ) {
        self.state = state
        self.splitsData = splitsData
        self._selected = selected
        self.onSplitCancel = onSplitCancel
        self.onSplitSelected = onSplitSelected
    }

    // MARK: - View body
    var body: some View {
        VStack(alignment: .center, spacing: 20) {
            Text(
                (splitsData.isEmpty ?  String.actionEmptySplitsToCompare: String.actionAvailableSplitsToCompare)
            )
            .font(.bold18)
            .foregroundColor(.colorTextTabbar)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(splitsData.filter { $0.finishTime != nil }) { split in
                        SplitResumeView(
                            split: split,
                            splitRunDate: split.runDate,
                            splitFinishTime: split.finishTime,
                            splits: split.splits,
                            isDeleteSplitAvailable: state.isDeleteSplitAvailable,
                            isUnselectSplitTimesAvailable: false,
                            onDeleteSplitTimes: {
                                state.onDeleteSplitTimes($0)
                            },
                            onEditSplitFinishTime: {
                                state.onEditSplitFinishTime($0, finishTime: $1)
                            }
                        )
                        .padding(.vertical, 8)
                        .background(isSelectedSplit(split) ? Color.colorPrimary : Color.clear)
                        .onTapGesture {
                            if isSelectedSplit(split) {
                                selected = nil
                            } else {
                                selected = split
                            }
                        }
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)

            HStack(spacing: 20) {
                ActionButton(data: .init(title: .cancel.uppercased())) {
                    onSplitCancel?()
                }

                ActionButton(data: .init(title: .selectSplit.uppercased())) {
                    onSplitSelected?(selected)
                }
                .disabled(selected == nil)
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .top)
        .background(Color.colorBackgroundGrayLight)
    }

    private func isSelectedSplit(_ split: SplitsToCompare) -> Bool {
        guard let selectedSplitRunDate = selected?.runDate else { return false }
        return split.runDate.compare(selectedSplitRunDate) == .orderedSame
    }
}

// MARK: - View previews
struct SplitsSelectorView_Previews: PreviewProvider {
    @State static var splitTime: SplitsToCompare? = .init(
        runDate: .now,
        finishTime: 876.123,
        splits: [
            .init(number: 1, time: 123.122),
            .init(number: 2, time: 213.211),
            .init(number: 3, time: 240.992),
            .init(number: 4, time: 279.982),
            .init(number: 5, time: 310.672),
            .init(number: 6, time: 350.432)
        ]
    )

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    SplitsSelectorView(
                        state: coverState,
                        splitsData: [
                            splitTime!,
                            .init(
                                runDate: .now,
                                finishTime: nil,
                                splits: [
                                    .init(number: 1, time: 123.122),
                                    .init(number: 2, time: 213.211),
                                    .init(number: 3, time: nil),
                                    .init(number: 4, time: nil),
                                    .init(number: 5, time: nil),
                                    .init(number: 6, time: nil)
                                ]
                            )
                        ],
                        selected: $splitTime
                    )
                    Spacer()
                }
                .background(Color.colorBackgroundGrayLight)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
