// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
//import Firebase

enum DocumentTabItem: TabBarItemProtocol {
    case cover
    case stageInfo

    var description: String {
        switch self {
            case .cover: return .coverTitle.uppercased()
            case .stageInfo: return .stageInfoTitle.uppercased()
        }
    }

    var icon: Image? {
        return nil
    }
}

struct DocumentView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: DocumentState

    // MARK: Private Properties
    @State private var selected: DocumentTabItem = .cover
    private var tabItems: [DocumentTabItem] = DocumentTabItem.allCases

    // MARK: - Initializers
    init(state: DocumentState) {
        self.state = state
    }

    // MARK: - View body
    var body: some View {
        GeometryReader { geometryProxy in
            VStack(alignment: .center, spacing: 0) {
                BackHeaderView(showOKSOS: true, onBackPressed:  {
                    state.onBackPressed()
                }, onOKPressed: {
                    state.onOKPressed()
                }, onSOSPressed: {
                    state.onSOSPressed()
                })

                CoverFieldsView(state: state)
                    .padding()

                switch selected {
                    case .cover:
                        CoverView(state: state.coverState)
                            .environmentObject(state)

                    case .stageInfo:
                        StageInfoView(state: state.stageInfoState)
                            .environmentObject(state)
                }

                Spacer()

                if state.isDocumentCreated {
                    MainTabbarView(tabItems: tabItems,
                                   selected: $selected)
                }
            }
            .onAppear() {
                state.onViewAppear(router: navigationRouter,
                                   safeAreaSize: geometryProxy.safeAreaInsets)
            }
        }
        .fullScreenCover(isPresented: $state.showOK) {
            OKView()
        }
        .fullScreenCover(isPresented: $state.showSOS) {
            SOSView()
        }
        .background(Color.colorBackgroundGrayLight)
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .top)
        .overlay {
            if state.showLoadingExport {
                ZStack {
                    Color.white.opacity(0.6)
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity
                        )
                        .ignoresSafeArea(.all)
                    
                    LottieView(
                        lottieFile: .loadingAnimation,
                        loop: true
                    )
                    .frame(
                        maxWidth: 100,
                        maxHeight: 100
                    )
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
            }
        }
        .messageBanner(show: $state.showMessageBanner,
                       data: state.messageBannerData)
        .popup(isPresented: $state.showPopup) {
            switch state.popupType {
                case .saveOrContinue:
                    ConfirmationView(
                        icon: .iconfolder,
                        message: .msgContinueSave,
                        actionCancelTitle: .back,
                        actionAcceptTitle: .save
                    ) {
                        state.onConfirmSaveAndBack()
                    } onConfirmCancel: {
                        state.onConfirmBack()
                    }

                case .exportToPDF(let document):
                    if state.isDocumentPortrait() {
                        FoldersExplorerView(
                            state: .init(foldersOriginType: .codriver,
                                         foldersExplorerType: .folder,
                                         defaultUrlFolder: document.fileUrl),
                            viewTitle: String.init(format: .msgExportPdfTitle,
                                                   (document.stageData.name ?? .pdf).uppercased()),
                            actionTitle: String.export
                        ) { folderDestination in
                            state.onExportToPDFConfirm(folderDestination?.url)
                        }
                    } else {
                        EmptyView()
                    }

                default:
                    EmptyView()
            }
        }
        .ignoresSafeArea(.keyboard)
        //.analyticsScreen(
         //   name: "Document",
           // extraParameters: [
             //  AnalyticsParameterScreenName: "\(type(of: self))",
              // AnalyticsParameterScreenClass: "\(type(of: self))"
            //]
        //)
    }
}

// MARK: - Private extension String
private extension String {
    static let loadingAnimation: String = "loading"
}

// MARK: - Private extension CGFloat
private extension CGFloat {

}

// MARK: - View previews
struct DocumentView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    DocumentView(state: documentState)
                        .environmentObject(
                            NavigationRouter(navStack: NavigationStackCompat())
                        )
                    Spacer()
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
