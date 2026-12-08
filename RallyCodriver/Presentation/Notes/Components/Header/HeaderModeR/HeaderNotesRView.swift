// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct HeaderNotesRView: View {
    // MARK: - View objects
    @ObservedObject var state: HeaderNotesRState
    @ObservedObject var notesState: NotesState
    @ObservedObject var canvasState: CanvasState

    // MARK: - Private properties
    @State private var showStartTimePicker = false

    private var tripGPSDataFont: Font {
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
        ZStack {
            Color.grayMediumDark
            HStack(alignment: .center, spacing: .paddingHeader) {
                leftSideView
                centerSideView
                rightSideView
            }
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
        }
        .background(NoteModeType.R.color)
        .onAppear() {
            state.onHeaderAppear()
        }
    }

    private var leftSideView: some View {
        VStack(alignment: .leading) {
            HStack(spacing: .padding) {
                AppLogoView()
                Spacer()
                SplitTimesView(
                    splitTime: notesState.currentTimedSplit,
                    finishTime: notesState.finishStageSplit
                )
                .frame(height: fixedWindowSize.proportionalHeight(with: .splitTimesHeightSize))
                .frame(minWidth: fixedWindowSize.proportionalWidth(with: .splitTimesMinWidthSize),
                       maxWidth: .infinity)
            }

            HStack(spacing: 0) {
                ChronometerButtonView(state: $state.chronometerState) {
                    state.onChronometerPressed()
                }
                .padding(.trailing,
                         state.stageStartTime != nil ? 0 : .paddingHeader)

                if state.stageStartTime != nil {
                    chronometerModeButton
                }

                TimedTimeView(
                    startTime: state.stageStartTime,
                    chronometerTime: $state.chronometerTimed
                )
                .onTapGesture {
                    if state.stageStartTime != nil {
                        showStartTimePicker.toggle()
                    }
                }
                .popup(isPresented: $showStartTimePicker) {
                    StartTimePickerView (time: notesState.stageRunSelected.time ?? .init(hours: 0, minutes: 0, seconds: 0)) 
                    { hours, minutes, seconds in
                        notesState.onStartTimeUpdate(hours, minutes, seconds)
                    }
                }
            }
        }
        .padding(.vertical, .paddingHeader)
        .padding(.leading, .paddingHeader)
    }

    private var centerSideView: some View {
        VStack(alignment: .center) {
            NoteModeView(mode: .R) { mode in
                notesState.onChangeModePressed(mode)
            }

            HStack(spacing: .paddingHeader) {
                if notesState.toolbarActions.count >= 2 {
                    ForEach(notesState.toolbarActions.prefix(upTo: 2), id: \.id) {
                        toolbarButton($0)
                    }
                }
            }
        }
        .padding(.bottom, .paddingHeader)
    }

    private var rightSideView: some View {
        VStack(alignment: .trailing) {
            timesView

            HStack(spacing: .paddingHeader) {
                if let toolbarAction = notesState.toolbarActions.last {
                    toolbarButton(toolbarAction)
                }

                StageTitlePageView(
                    currentStage: notesState.stageNum,
                    name: notesState.stageRunSelected.name,
                    description: $notesState.stageRunSelectedDistance
                )
            }
        }
        .padding(.vertical, .paddingHeader)
        .padding(.trailing, .paddingHeader)
    }

    private var timesView: some View {
        HStack(spacing: .paddingHeader / 2) {
            TripTimeView(title: .time,
                         data: $state.currentTime)

            TripTimeView(title: .toFinish,
                         data: $state.totalDistanceMoved,
                         dataFont: tripGPSDataFont)
            .contextMenu() {
                Button(String.reset) {
                    state.onResetTripTotal()
                }
            }

            TripTimeView(title: .totalTripDistance,
                         data: $state.partialDistanceMoved,
                         dataFont: tripGPSDataFont)
            .contextMenu() {
                Button(String.reset) {
                    state.onResetTripPartial()
                }
            }
        }
    }

    private func toolbarButton(_ toolbarAction: ToolbarAction) -> some View {
        ToolbarActionButton(
            toolAction: toolbarAction,
            currentCanvasTool: canvasState.currentTool
        ) { toolbarAction in
            notesState.manageToolAction(toolbarAction,
                                        currentTool: canvasState.currentTool)
        }.asAnyView
    }

    private var chronometerModeButton: some View {
        Button {
            state.onChronometerModePressed()
        } label: {
            Text(state.chronometerMode.title)
                .font(.bold20)
                .foregroundColor(.white)
                .frame(width: fixedWindowSize.proportionalWidth(with: 72),
                       height: fixedWindowSize.proportionalHeight(with: 72))
                .background(Circle().fill(state.chronometerMode.color))
        }
        .frame(maxHeight: .infinity)
        .padding(.horizontal)
        .background(Color.colorBackgroundGrayDarkerLight)
        .padding(.horizontal, -8)
        .zIndex(-1)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let headerLineHeight: CGFloat = 16
    static let paddingHeader: CGFloat = 8
    static let padding: CGFloat = 16
    static let splitTimesMinWidthSize: CGFloat = 312
    static let splitTimesHeightSize: CGFloat = 96
    static let noteModePadding: CGFloat = 7
}

struct HeaderNotesRView_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            VStack(spacing: 80) {
                HeaderNotesRView(
                    state: .init(stageDistance: 15_120,
                                 stageStartTime: "19:30"),
                    notesState: notesState,
                    canvasState: canvasState)
                .frame(height: proxy.size.proportionalHeight(with: 312))
            }
        }
    }
}
