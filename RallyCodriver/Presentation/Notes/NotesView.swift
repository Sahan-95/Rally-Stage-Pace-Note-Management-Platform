// Copyright ©2023 Rally Innovation. All rights reserved.

import SwiftUI
import PencilKit
import NavigationStack
//import Firebase

struct NotesView: View {
    // MARK: - View objects
    @Environment(\.undoManager) private var undoManager

    @EnvironmentObject private var appDelegate: AppDelegate
    @EnvironmentObject private var router: NavigationRouter
    @ObservedObject var state: NotesState
    @ObservedObject var canvasState: CanvasState

    // MARK: Private Properties

    private var updateMagicButtonsVisibility: Binding<Bool> {
        .init(get: { state.showMagicButtons },
              set: { _ in })
    }
    
    private var showMessageBanner: Binding<Bool> {
        .init(get: { state.showMessageBanner },
              set: { state.showMessageBanner($0) })
    }
    
    private var magicButtonsMaxTopPosition: CGFloat {
        fixedWindowSize.proportionalHeight(with: .headerHeightSize)
    }

    private var screenHeight: CGFloat {
        state.settingsOrientation == .landscape ? fixedWindowSize.width : fixedWindowSize.height
    }

    private var availableDeviceOrientation: UIInterfaceOrientationMask {
        if UIApplication.shared.statusBarOrientation == .portraitUpsideDown {
            UIInterfaceOrientationMask.portraitUpsideDown
        } else {
            UIInterfaceOrientationMask.portrait
        }
    }

    // MARK: - View body
    var body: some View {
        ZStack(alignment: .top) {
            GeometryReader { geometryProxy in
                VStack(spacing: 0) {
                    headerView
                        .zIndex(1)
                    ZStack(alignment: .top) {
                        HStack(spacing: 0) {
                            // Horizontal Padding
                            if let canvasHorizontalSpacing = canvasState.canvasHorizontalSpacing, canvasHorizontalSpacing > 0 {
                                Spacer(minLength: canvasHorizontalSpacing / 2)
                                    .frame(width: canvasHorizontalSpacing / 2)
                            }

                            let _ = updateVisibleCanvasPage(with: geometryProxy)
                            CanvasScrollView(
                                notesState: state,
                                canvasState: canvasState
                            )
                            .frame(
                                width: canvasState.canvasPageWidth
                            )

                            // Horizontal Padding
                            if let canvasHorizontalSpacing = canvasState.canvasHorizontalSpacing, canvasHorizontalSpacing > 0 {
                                Spacer(minLength: canvasHorizontalSpacing / 2)
                                    .frame(width: canvasHorizontalSpacing / 2)
                            }
                        }
                        .background(Color.colorBackgroundLightest)

                        VStack {
                            Spacer()
                            Color.colorBackgroundLightest
                                .frame(height: geometryProxy.safeAreaInsets.bottom, alignment: .bottom)
                                .zIndex(1)
                                .ignoresSafeArea(.all)
                        }
                        .ignoresSafeArea(.all)

                        // Tools selector for R mode
                        if state.showToolsSelector {
                            HeaderToolSelector(
                                canvasState: canvasState,
                                notesState: state,
                                toolbarItems: state.canvasTools
                            ) { canvasTool, toolbarItem in
                                state.onToolbarItemPressed(toolbarItem,
                                                           currentTool: canvasTool)
                            }
                        }
                    }
                }

                if updateMagicButtonsVisibility.wrappedValue {
                    magicButtonsView(magicButtonsMaxTopPosition)
                }
            }
        }
        .onAppear() {
            state.onNotesAppear(
                router: router,
                mainWindowSize: fixedWindowSize,
                undoManager: undoManager,
                canvasState: canvasState
            )
            UIApplication.shared.isIdleTimerDisabled = true
            DispatchQueue.main.async {
                changeOrientation(simpleOrientation: state.settingsOrientation)
            }
        }
        .onDisappear {
            state.onNotesDissapear()
            UIApplication.shared.isIdleTimerDisabled = false
            DispatchQueue.main.async {
                appDelegate.lockOrientation(to: availableDeviceOrientation)
            }
        }
        .onBackgrounded {
            state.onNotesDissapear()
        }
        .onChange(of: state.settingsOrientation) { newValue in
            changeOrientation(simpleOrientation: newValue)
        }
        .onChange(of: state.showMagicButtons) { showMagicButtons in
            if !showMagicButtons {
                canvasState.restoreToCurrentTool()
            }
        }
        .onChange(of: state.changeToModeN) { changeToModeN in
            if changeToModeN {
                state.onChangeModePressed(.R)
                state.changeToModeN = false
            }
        }
        .fullScreenCover(isPresented: $state.showManagePages) {
            PagesView(canvasState: canvasState, notesState: state)
        }
        .messageBanner(show: showMessageBanner,
                       data: state.messageBannerData)
        .overlay {
            if state.showAddAnimation {
                switch canvasState.scrollMode {
                    case .roll:
                        VStack {
                            Spacer()
                            addAnimation
                        }
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity
                        )
                        
                    case .fullPage:
                        HStack(alignment: .bottom) {
                            Spacer()
                            addAnimation
                        }
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity
                        )
                }
            }
        }
        .overlay {
            if state.showLoading {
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
        .popup(isPresented: $state.showBackConfirmation) {
            ConfirmationView(
                message: .msgNotesExit,
                actionCancelTitle: .cancel,
                actionAcceptTitle: .exit,
                onConfirmAccept: {
                    state.onConfirmBack()
                }
            )
        }
        .sheet(isPresented: $state.showSubscription) {
            SubscriptionsView(state: SubscriptionsState())
            //    .interactiveDismissDisabled()
        }
#if RC_SUSCRIPTIONS
        .subscriptionStatusTask(for: Constants.skSubscriptionGrouptId) { taskState in
            if let value = taskState.value {
                state.validSubscription = !value
                    .filter { $0.state != .revoked && $0.state != .expired }
                    .isEmpty
            } else {
                state.validSubscription = false
            }
        }
#endif
        //.analyticsScreen(
         //   name: "Notes",
           // extraParameters: [
              //  AnalyticsParameterScreenName: "\(type(of: self))",
               // AnalyticsParameterScreenClass: "\(type(of: self))"
         //   ]
        //)
    }
    
    // MARK: - Private views
    private var addAnimation: some View {
        LottieView(
            lottieFile: .addAnimation,
            loop: true
        )
        .frame(
            width: .addAnimationSize,
            height: .addAnimationSize
        )
    }
    
    private var headerView: some View {
        VStack(spacing: 0) {
            switch state.notesMode {
                case .N:
                    HeaderNotesNView(
                        state: state.headerNState,
                        notesState: state,
                        canvasState: canvasState) {
                            // On back pressed
                            DispatchQueue.main.async {
                                state.onBackPressed()
                            }
                        }
                    
                case .R:
                    HeaderNotesRView(
                        state: state.headerRState,
                        notesState: state,
                        canvasState: canvasState)
                
                case .P:
                    HeaderNotesNView(
                        state: state.headerPState,
                        notesState: state,
                        canvasState: canvasState) {
                            // On back pressed
                            DispatchQueue.main.async {
                                state.onBackPressed()
                            }
                        }
            }
        }
        .frame(height: fixedWindowSize.proportionalHeight(with: .headerHeightSize))
    }
    
    private func magicButtonsView(_ maxTopPosition: CGFloat) -> some View {
        MagicButtonContainerView(
            canvasState: canvasState,
            magicButtons: state.magicButtons.compactMap{$0},
            maxTopPosition: maxTopPosition
        )
    }

    // MARK: Private Functions
    private func changeOrientation(simpleOrientation: SimpleOrientation) {
        appDelegate.lockOrientation(to: simpleOrientation.orientationMask)
        state.onOrientationChanged(simpleOrientation.deviceOrientation)
    }

    private func updateVisibleCanvasPage(with geometryProxy: GeometryProxy) {
        let headerSize = fixedWindowSize.proportionalHeight(with: .headerHeightSize)
        let visibleCanvasSize = (screenHeight - headerSize) - geometryProxy.safeAreaInsets.verticalSafeArea
        canvasState.visibleCanvasPageHeight = visibleCanvasSize
    }
}

// MARK: - Private extensions
private extension CGFloat {
    static let headerHeightSize: CGFloat = 312
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 8
    static let addAnimationSize: CGFloat = 100
}

private extension String {
    static let loadingAnimation: String = "loading"
    static let addAnimation: String = "add_page_lottie"
}

struct NotesView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            NotesView(
                state: notesState,
                canvasState: canvasState
            )
        }
        .environmentObject(AppDelegate())
        .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
    }
}
