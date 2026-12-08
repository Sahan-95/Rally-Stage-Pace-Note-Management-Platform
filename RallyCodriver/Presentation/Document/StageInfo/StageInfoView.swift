// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack

class StageInfoModeData: ObservableObject {
    @Published var isEditing: Bool = false    
    
    init(isEditing: Bool) {
        self.isEditing = isEditing
    }
}

struct StageInfoView: View {
    // MARK: - View objects
    @EnvironmentObject var documentState: DocumentState
    @ObservedObject var state: StageInfoState

    // MARK: - View body
    var body: some View {
        VStack(alignment: .center) {
            HStack {
                StageInfoItemView(
                    state: state,
                    stageInfoType: .description
                )
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                
                StageInfoItemView(
                    state: state,
                    stageInfoType: .ratings
                )
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
            }
            
            HStack {
                StageInfoItemView(
                    state: state,
                    stageInfoType: .tyresElection
                )
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                
                StageInfoItemView(
                    state: state,
                    stageInfoType: .tyresPressuresAndTemperature
                )
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
            }
        }
        .padding()
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
        .keyboardAdaptive()
    }
}

struct StageInfoView_Previews: PreviewProvider {
    static var previews: some View {
        StageInfoView(
            state: stageInfoState
        )
        .environmentObject(documentState)
    }
}
