// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
//import Firebase

struct HomeView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: HomeState
    
    // MARK: - Initializers
    init(state: HomeState) {
        self.state = state
    }
    
    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            HomeHeaderView(userLogo: state.codriverLogo)
            
            ZStack(alignment: .top) {
                Image.imageHomeBack
                    .resizable()
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
                    .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: fixedWindowSize.proportionalHeight(with: .verticalSpace)) {
                    topViews
                        .padding(.vertical,
                                 fixedWindowSize.proportionalHeight(with: .verticalSpace))
                    FoldersView(state: state.foldersState)
                }
                .padding(.horizontal,
                         fixedWindowSize.proportionalWidth(with: .horizontalSpace))
                .padding(.bottom)
            }
        }
        .onAppear {
            state.onViewAppear(router: navigationRouter)
        }
        /*
        .fullScreenCover(
            isPresented: $state.showPdf,
            content: {
                if let dataToShow = state.dataToShow {
                    RCPDFView(title: dataToShow.0,
                              pdfURL: dataToShow.1,
                              numPage: dataToShow.2 ?? 0)
                }
            }
        )*/
        .fullScreenCover(
            isPresented: $state.showImage,
            content: {
                if let dataToShow = state.dataToShow {
                    ZoomableImageView(title: dataToShow.0,
                                      image: dataToShow.1)
                }
            }
        )

        .background(Color.colorBackgroundLightest)
        .messageBanner(show: $state.showMessageBanner,
                       data: state.messageBannerData)
        .popup(isPresented: $state.showPopup) {
            switch state.popupType {
                case .selectRallyOnAction(let rallyURL):
                    FoldersExplorerView(
                        state: .init(foldersOriginType: .codriver,
                                     foldersExplorerType: .rally,
                                     defaultUrlFolder: rallyURL),
                        viewTitle: .selectRallyOnAction,
                        actionTitle: String.select
                    ) { folderDestination in
                        state.onRallyOnActionChangeConfirm(folderDestination)
                    }

                case .removeAllActiveDocuments:
                    ConfirmationView(
                        message: .msgRemoveAllActiveDocuments,
                        actionCancelTitle: .cancel,
                        actionAcceptTitle: .deleteActiveDocuments,
                        onConfirmAccept: {
                            state.onConfirmDeleteAllActiveDocuments()
                        }
                    )

                default:
                    EmptyView()
            }
        }
        .sheet(isPresented: $state.showSubscription) {
            SubscriptionsView(state: SubscriptionsState())
            //    .interactiveDismissDisabled()
        }
#if RC_SUSCRIPTIONS
        .subscriptionStatusTask(for: Constants.skSubscriptionGrouptId) { taskState in
            if let value = taskState.value {
                state.showSubscription = value
                    .filter { $0.state != .revoked && $0.state != .expired }
                    .isEmpty
            }
        }
#endif
        //.analyticsScreen(
            //name: "Home",
            //extraParameters: [
              // AnalyticsParameterScreenName: "\(type(of: self))",
              // AnalyticsParameterScreenClass: "\(type(of: self))"
            //]
       // )
    }
    
    // MARK: - Private views
    private var topViews: some View {
        HStack(alignment: .center,
               spacing: fixedWindowSize.proportionalWidth(with: .horizontalSpace)) {
            ActiveDocumentsView(
                items: state.activeDocuments,
                actionRemove: { url in
                    state.onDeleteActiveFile(url)
                },
                actionClicked:{ (url, fileType) in
                    state.onOpenSelectedDocument(url, fileType)},
                actionRemoveAll: {
                    state.onDeleteAllActiveDocuments()
                }
            )

            RallyOnActionView(
                rallyOnAction: state.rallyOnAction
            ) { _ in
                state.onRallyOnActionPressed()
            } onRallyChange: { _ in
                state.onRallyOnActionChange()
            } onRallyRemove: { _ in
                state.onRallyOnActionRemove()
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let horizontalSpace: CGFloat = 40
    static let verticalSpace: CGFloat = 40
}

// MARK: - View previews
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    HomeView(state: HomeState())
                        .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
                    Spacer()
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
