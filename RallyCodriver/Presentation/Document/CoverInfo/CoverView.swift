// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack

struct CoverView: View {
    // MARK: - View objects
    @EnvironmentObject var documentState: DocumentState
    @ObservedObject var state: CoverState

    // MARK: - View body
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            StageTypeHeaderView(state: state)
            
            if documentState.isDocumentCreated && documentState.needShowRuns && !state.showSplitsSelector {
                StageRunsView(state: state,
                              stageRunsInfo: $state.stageRunsInfo)
            }

            if state.showSplitsSelector {
                SplitsSelectorView(
                    state: state,
                    splitsData: state.availableSplits,
                    selected: $state.splitsToCompareSelected,
                    onSplitCancel: {
                        state.onCancelSplitToCompare()
                    },
                    onSplitSelected: {
                        state.onSelectSplitToCompare($0)
                    }
                )
                .padding(.top)
            }

            if let splitsToCompareSelected = state.splitsToCompareSelected {
                VStack(alignment: .leading, spacing: 20) {
                    Text(String.selectedSplitTitle.uppercased())
                        .font(.bold18)
                        .foregroundColor(.colorTextTabbar)
                        .padding(.horizontal)

                    SplitResumeView(
                        splitRunDate: splitsToCompareSelected.runDate,
                        splitFinishTime: splitsToCompareSelected.finishTime,
                        splits: splitsToCompareSelected.splits,
                        isDeleteSplitAvailable: false,
                        isUnselectSplitTimesAvailable: true,
                        onUnselectSplitTimes: {
                            state.onUnselectSplitTimes()
                        },
                        onEditSplitFinishTime: {
                            state.onEditSplitFinishTime(splitsToCompareSelected, finishTime: $1)
                        }
                    )
                    .contextMenu {
                        Button(role: .destructive) {
                            state.unSelectSplitToCompare()
                        } label: {
                            Label(String.unselect,
                                  systemImage: "trash")
                        }
                    }
                }
                .padding(.vertical)
            }

            Spacer()

            if !state.showSplitsSelector {
                DocumentActionsView(state: state)
            }
        }
        .padding(.vertical)
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .top)
        .background(Color.colorBackgroundGrayLight)
        .messageBanner(show: $state.showMessageBanner,
                       data: state.messageBannerData)
        .popup(isPresented: $state.showPopup) {
            switch state.popupType {
                case .selectSplitsFromDocument:
                    FoldersExplorerView(
                        state: .init(foldersOriginType: .codriver,
                                     foldersExplorerType: .fileRC),
                        viewTitle: .compareSplitsDocumentsTitle,
                        actionTitle: .importSplits
                    ) { documentSelected in
                        state.onSearchSplitsToCompareConfirm(documentSelected)
                    }

                default:
                    EmptyView()
            }
        }
        .onAppear() {
            state.initDefaultSelectSplitToCompare()
        }
    }
}

// MARK: - View previews
struct CoverView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    CoverView(state: coverState)
                    Spacer()
                }
                .environmentObject(documentState)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
