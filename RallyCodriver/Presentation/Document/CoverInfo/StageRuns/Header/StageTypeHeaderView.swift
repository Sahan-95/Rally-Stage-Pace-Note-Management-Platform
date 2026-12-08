// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct StageTypeHeaderView: View {
    // MARK: - View objects
    @EnvironmentObject var documentState: DocumentState
    @ObservedObject var state: CoverState

    @State private var isNewActionsVisible = false

    // MARK: - View body
    var body: some View {
        stageTypeHeaderView
    }

    private var stageTypeHeaderView: some View {
        VStack(spacing: 0) {
            selectStageTypeHeaderView
            stageTypeView
        }
    }

    private var selectStageTypeHeaderView: some View {
        if documentState.isDocumentCreated {
            return EmptyView().asAnyView
        } else {
            return VStack {
                Text(String.titleCoverSelectType)
                    .font(.bold20)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.padding)
            }
            .frame(height: fixedWindowSize.proportionalHeight(with: .selectTypeTitleHeight))
            .background(Color.grayDarkest)
            .asAnyView
        }
    }

    private var stageTypeView: some View {
        HStack {
            if let stageTypeSelected = documentState.stageTypeSelected, documentState.isDocumentCreated {
                stageSelectedView(stageTypeSelected)
            } else {
                stagesTypesAvailablesView
            }
        }
        .padding(.smallPadding)
        .frame(maxWidth: .infinity)
        .frame(height: fixedWindowSize.proportionalHeight(with: .selectTypesHeight))
        .background(Color.grayDark)
    }

    private func stageSelectedView(_ stageTypeSelected: StageType) -> some View {
        HStack {
            StageTypeButton(isSelected: true,
                            type: stageTypeSelected) { _ in
                // Nothing to do
            }
            .disabled(true)
            .frame(maxWidth: fixedWindowSize.proportionalWidth(with: .stageTypeButtonWidth))

            Spacer()

            ActionButton(
                data: ActionButtonData(
                    title: .splits.uppercased()
                )
            ) {
                isNewActionsVisible.toggle()
            }
            .popover(isPresented: $isNewActionsVisible,
                     arrowEdge: .bottom) {
                VStack(alignment: .leading, spacing: 12) {
                    if state.isSplitsActionAvailable {
                        Button(action: {
                            isNewActionsVisible.toggle()
                            state.onCompareSplitsPressed()
                        }, label: {
                            Text(String.actionAvailableSplits)
                                .font(.medium18)
                                .foregroundColor(.colorTextTabbar)
                        })

                        Divider()
                    }

                    Button(action: {
                        isNewActionsVisible.toggle()
                        state.onSearchSplitsToCompare()
                    }, label: {
                        Text(String.importSplits)
                            .font(.medium18)
                            .foregroundColor(.colorTextTabbar)
                    })
                }
                .padding()
            }

            ActionButton(
                data: .init(
                    title: .actionExportPdf.uppercased()
                )
            ) {
                documentState.onExportToPDFPressed()
            }
        }
    }

    private var stagesTypesAvailablesView: some View {
        HStack {
            stageTypeButtonView(.specialStage,
                                isSelected: documentState.isStageTypeSelected(.specialStage))
            stageTypeButtonView(.shakedown,
                                isSelected: documentState.isStageTypeSelected(.shakedown))
            stageTypeButtonView(.test,
                                isSelected: documentState.isStageTypeSelected(.test))
            stageTypeButtonView(.notebook,
                                isSelected: documentState.isStageTypeSelected(.notebook))
        }
    }

    private func stageTypeButtonView(_ type: StageType, isSelected: Bool = false) -> some View {
        StageTypeButton(isSelected: isSelected,
                        type: type) { type in
            documentState.onSelectStageType(type)
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let smallPadding: CGFloat = 12
    static let padding: CGFloat = 20
    static let selectTypeTitleHeight: CGFloat = 100
    static let selectTypesHeight: CGFloat = 120
    static let stageTypeButtonWidth: CGFloat = 440
    static let cornerRadius: CGFloat = 8
}

// MARK: - View previews
struct StageTypeHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    StageTypeHeaderView(state: coverState)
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
