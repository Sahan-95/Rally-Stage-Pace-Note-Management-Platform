// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct StageRunsView: View {
    // MARK: - View objects
    @ObservedObject var state: CoverState

    // MARK: - Public properties
    @Binding var stageRunsInfo: [StageRunViewData]

    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .center) {
                    if stageRunsInfo.isNotEmpty {
                        StageRunHeaderView(distanceUnitType: state.distanceUnitType)

                        ForEach(stageRunsInfo, id: \.id) { stageRun in
                            StageRunView(state: state,
                                         stageRunData: stageRun) {
                                state.onStageRunModified()
                            }
                        }
                    }
                }
                .padding(.top)
                .padding(.vertical)
                .background(Color.white)

                if state.isAddStageRunEnable {
                    HStack {
                        ActionButton(
                            data: .init(title: .actionAddStage.uppercased(),
                                        icon: .iconAdd)
                        ) {
                            state.onAddStageRun()
                        }
                        .disabled(!state.isAddStageRunEnable)
                        Spacer()
                    }
                    .padding(.vertical)
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxWidth: .infinity)
            .background(Color.colorBackgroundGrayLight)
        }
    }
}

// MARK: - View previews
struct StageRunsView_Previews: PreviewProvider {
    @State static var stageRunsInfo: [StageRunViewData] = [
        stageRunViewData
    ]

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    StageRunsView(state: coverState,
                                  stageRunsInfo: $stageRunsInfo)

                    Text("")
                }
                .padding(.top)
                .frame(maxWidth: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
