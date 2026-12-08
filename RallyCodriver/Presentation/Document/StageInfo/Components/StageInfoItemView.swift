// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack

struct StageInfoItemView: View {
    // MARK: - View objects
    @EnvironmentObject var documentState: DocumentState
    @ObservedObject var state: StageInfoState
    var stageInfoType: StageInfoType

    // MARK: - Private properties
    @State public var isEditing = false

    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            editHeaderView
            contentView
        }
        .padding(.bottom, .componentPadding)
        .padding(.horizontal, .componentPadding)
        .frame(maxWidth: .infinity)
        .background(Color.colorBackgroundGray)
        .cornerRadius(.cornerRadius)
    }
    
    // MARK: - Private views
    private var editHeaderView: some View {
        ZStack(alignment: .center) {
            HStack(alignment: .center) {
                EditButton(isEditing: $isEditing) { isEditing in
                    if !isEditing {
                        documentState.onStageInfoUpdated()
                    }
                }
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .trailing)

            Text(stageInfoType.title.uppercased())
                .font(.bold16)
                .lineLimit(1)
                .foregroundColor(.white)
                .padding(.horizontal)
        }
        .frame(height: fixedWindowSize.proportionalHeight(with: .headerHeight))
    }
    
    private var contentView: some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(Color.colorBackgroundGrayLight)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
            
            switch stageInfoType {
                case .description:
                    DescriptionView(
                        text: $state.stageDescription,
                        isEditing: isEditing
                    )

                case .ratings:
                    RatingsView(
                        ratings: state.stageRatings,
                        isEditing: $isEditing
                    )


                case .tyresElection:
                    TyresElectionsView(
                        tyreElection: state.stageTyresElections[0],
                        isEditing: isEditing
                    )

                case .tyresPressuresAndTemperature:
                    TyresPressuresAndTemperaturesView(
                        tyrePressureAndTemperature: state.stageTyresPressuresAndTemperatures[0],
                        isEditing: isEditing
                    )
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .center)
        .cornerRadius(.cornerRadius,
                      corners: [.bottomLeft, .bottomRight])
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let headerHeight: CGFloat = 98
    static let componentPadding: CGFloat = 2
    static let cornerRadius: CGFloat = 8
}

// MARK: - View Previews
struct StageInfoItemView_Previews: PreviewProvider {
    static private let state = StageInfoState(stageInfo: .init(ratings: [],
                                                               tyresElections: [],
                                                               tyresPressuresAndTemperatures: [],
                                                               audioFiles: []))
    
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                StageInfoItemView(state: state,
                                  stageInfoType: .description)
                .frame(maxHeight: .infinity,
                       alignment: .top)
                .padding(20)
            }
            .environmentObject(NavigationRouter(navStack: .init()))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}


