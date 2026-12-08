// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct DocumentActionsView: View {
    // MARK: - View objects
    @EnvironmentObject var documentState: DocumentState
    @EnvironmentObject var navigationRouter: NavigationRouter
    @ObservedObject var state: CoverState

    
    // MARK: - View body
    var body: some View {
        actionsView
    }

    private var actionsView: some View {
        if !documentState.isDocumentCreated {
            return ActionButton(
                data: .init(title: .titleCoverCreateDocument.uppercased())
            ) {
                documentState.onCreateDocumentPressed()
            }
            .disabled(!state.isCreateDocumentEnable)
            .asAnyView
        } else {
            return StartDocumentButton(
                showResumeButton: documentState.showResumeButton,
                lastShownPage: documentState.lastShownPage,
                startAction: {
                    documentState.onStartNotesPressed(true)
                }, resumeAction: {
                    documentState.onStartNotesPressed(false)
                })
            .padding(.horizontal)
            .disabled(!state.isStartNotesEnable)
            .asAnyView
        }
    }
}

// MARK: - View previews
struct DocumentActionsView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    DocumentActionsView(state: coverState)
                    Spacer()
                }
                .environmentObject(documentState)
                .padding(.top)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
