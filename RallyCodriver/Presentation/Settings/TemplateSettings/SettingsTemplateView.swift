// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
//import Firebase

struct SettingsTemplateView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: SettingsTemplateState

    @State private var favoriteUrl: URL? = nil

    // MARK: - Body View
    var body: some View {
        VStack(spacing: 30) {
            SettingsHeaderView(headerTitle: .settingsTemplates) {
                state.onBackPressed()
            }

            VStack() {
                templatesHeader
                    .padding(.top)
                    .padding(.horizontal)

                ScrollView(showsIndicators: false) {
                    VStack() {
                        ForEach(state.settingsTemplates, id: \.id) { settings in
                            templateButtonView(state: state,
                                               settings: settings)
                        }
                        .padding(.top)
                    }
                    .padding(.horizontal)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .padding(.horizontal)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: .colorShadow, radius: 4)
            .padding(20)
        }
        .background(Color.colorBackgroundLightest)
        .onAppear() {
            state.onViewAppear(router: navigationRouter)
        }
        .messageBanner(
            show: $state.showMessageBanner,
            data: state.messageBannerData
        )
       // .analyticsScreen(
           // name: "Settings - Templates",
           // extraParameters: [
             //   AnalyticsParameterScreenName: "\(type(of: self))",
               // AnalyticsParameterScreenClass: "\(type(of: self))"
           // ]
       // )
    }

    // MARK: - Private Views
    private var templatesHeader: some View {
        HStack {
            Spacer()
            
            ActionButton(
                data: ActionButtonData(
                    title: .newSettings.uppercased(),
                    icon: Image.iconMore
                )
            ) {
                state.onNewSettingsPressed()
            }
            .frame(maxWidth: .infinity,
                   alignment: .topTrailing)
        }
    }

    private func templateButtonView(state: SettingsTemplateState,
                                    settings: SettingsData) -> some View {
        SettingsTemplateButton(
            settings: settings,
            isDefaultSettings: state.isDefaultTemplate(settings)
        ) {
            state.onSettingsTemplatePressed($0)
        } onCopyPressed: {
            state.onCopySettings($0)
        } onDeletePressed: {
            state.onDeleteSettings($0)
        } onAddFavoritePressed: { isFavorite, settings in
            state.onAddFavoritePressed(isFavorite, settings)
        }
    }
}

struct SettingsTemplateView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            VStack {
                SettingsTemplateView(state: SettingsTemplateState())
                Spacer()
            }
            .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
