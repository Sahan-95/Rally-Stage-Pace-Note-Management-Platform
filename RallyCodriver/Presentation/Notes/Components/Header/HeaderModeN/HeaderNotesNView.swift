// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct HeaderNotesNView: View {
    // MARK: - View objects
    @ObservedObject var state: HeaderNotesNState
    @ObservedObject var notesState: NotesState
    @ObservedObject var canvasState: CanvasState

    // MARK: - Public properties
    var onBackPressed: (() -> ())? = nil

    // MARK: - Private properties
    @State private var showEditTotalTripTextView = false
    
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

    private var toolbarButtonSize: CGFloat {
        fixedWindowSize.proportionalWidth(with: .toolbarButtonSize)
    }

    private var threeButtonsColumnWidth: CGFloat {
        (toolbarButtonSize * 3) + (.padding * 2)
    }

    private var twoButtonsColumnWidth: CGFloat {
        (toolbarButtonSize * 2) + .padding
    }

    // MARK: - View body
    var body: some View {
        ZStack {
            Color.grayMediumDark
            VStack(spacing: 0) {
                HStack(alignment: .center, spacing: .headerSectionSpacing) {
                    BackButtonView(onBackPressed: onBackPressed)
                        .frame(width: threeButtonsColumnWidth, alignment: .leading)
                        .frame(maxHeight: .infinity)

                    leftSideView
                        .frame(width: threeButtonsColumnWidth, alignment: .leading)

                    NoteModeView(mode: .N, preferredWidth: twoButtonsColumnWidth) { mode in
                        notesState.onChangeModePressed(mode)
                    }
                    .frame(width: twoButtonsColumnWidth)
                    .padding(.top, -.paddingHeader)

                    settingsView
                        .frame(width: toolbarButtonSize)

                    tripPanelsView
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, .headerHorizontalPadding)
                .padding(.vertical, .paddingHeader)
                .frame(maxHeight: .infinity)

                toolbarView
            }
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
        }
        .background(NoteModeType.N.color)
    }

    private var leftSideView: some View {
        HStack(spacing: .padding) {
            ForEach(notesState.toolbarActions.filter { $0.type != .settings }, id: \.id) {
                ToolbarActionButton(
                    toolAction: $0
                ) { toolbarAction in
                    notesState.manageToolAction(toolbarAction,
                                                currentTool: canvasState.currentTool)
                }
            }
        }
    }

    private var settingsView: some View {
        HStack(spacing: .padding) {
            ForEach(notesState.toolbarActions.filter { $0.type == .settings }, id: \.id) {
                ToolbarActionButton(
                    toolAction: $0
                ) { toolbarAction in
                    notesState.manageToolAction(toolbarAction,
                                                currentTool: canvasState.currentTool)
                }
            }
        }
    }

    private var tripPanelsView: some View {
        HStack(spacing: .padding) {
            TripTimeView(title: .totalTripDistance,
                         data: $state.totalDistanceMoved,
                         dataFont: tripGPSDataFont,
                         vSpacing: 8)
                .contextMenu() {
                    Button(String.edit) {
                        showEditTotalTripTextView.toggle()
                    }
                    Button(String.reset) {
                        state.onResetTripTotal()
                    }
                }
                .popup(isPresented: $showEditTotalTripTextView) {
                    EditTotalDistanceView(state: state, units: notesState.distanceUnitType.rawValue)
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)

            TripTimeView(title: .partialTripDistance,
                         data: $state.partialDistanceMoved,
                         dataFont: tripGPSDataFont,
                         vSpacing: 8)
                .onTapGesture {
                    state.onResetTripPartial()
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
        }
        .frame(maxHeight: .infinity)
    }

    private var toolbarView: some View {
        HeaderToolbarNView(
            canvasState: canvasState,
            notesState: notesState,
            tools: notesState.canvasTools,
            stageInfoNum: notesState.stageNum,
            stageInfoName: notesState.stageRunSelected.name,
            stageInfoDistance: $notesState.stageRunSelectedDistance,
            leadingColumnWidth: threeButtonsColumnWidth,
            middleColumnWidth: threeButtonsColumnWidth,
            modeColumnWidth: twoButtonsColumnWidth,
            settingsColumnWidth: toolbarButtonSize,
            groupSpacing: .headerSectionSpacing,
            horizontalPadding: .headerHorizontalPadding
        ) { canvasCurrentTool, toolbarItem in
            notesState.manageToolAction(toolbarItem,
                                        currentTool: canvasCurrentTool)
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let paddingHeader: CGFloat = 8
    static let padding: CGFloat = 8
    static let headerSectionSpacing: CGFloat = 8
    static let headerHorizontalPadding: CGFloat = 8
    static let toolbarButtonSize: CGFloat = 94
}

struct HeaderNotesNView_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            VStack(spacing: 80) {
                HeaderNotesNView(
                    state: .init(),
                    notesState: notesState,
                    canvasState: canvasState
                )
                .frame(height: proxy.size.proportionalHeight(with: 312))
            }
        }
    }
}
