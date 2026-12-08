// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
//import Firebase

struct PersonalDocumentsView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: PersonalDocumentsState

    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            HomeHeaderView(userLogo: state.codriverLogo)

            VStack(spacing: fixedWindowSize.proportionalHeight(with: .verticalSpace)) {
                FoldersView(state: state.foldersState)
            }
            .padding(.horizontal,
                     fixedWindowSize.proportionalWidth(with: .horizontalSpace))
            .padding(.vertical)
        }
        .onAppear {
            state.onViewAppear(router: navigationRouter)
        }
        .background(Color.colorBackgroundLightest)
        .messageBanner(show: $state.showMessageBanner,
                       data: state.messageBannerData)
        //.analyticsScreen(
         //   name: "Personal Documents",
           // extraParameters: [
             //   AnalyticsParameterScreenName: "\(type(of: self))",
               // AnalyticsParameterScreenClass: "\(type(of: self))"
          //  ]
       // )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let horizontalSpace: CGFloat = 40
    static let verticalSpace: CGFloat = 40
}

// MARK: - View previews
struct PersonalDocumentsView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    PersonalDocumentsView(state: PersonalDocumentsState())
                        .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
                    Spacer()
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
