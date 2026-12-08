// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
//import Firebase

struct GlobalSettingsView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: GlobalSettingsState

    // MARK: - Private properties
    private var versionFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .regular10
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .regular14
            case iPadSizes.big.rawValue...:
                return .regular16
            default:
                return .regular12
        }
    }
    
    // MARK: - View body
    var body: some View {
        VStack(spacing: .verticalSpace) {
            HomeHeaderView(userLogo: state.codriverLogo)

            ScrollView(showsIndicators: false) {
                VStack(spacing: fixedWindowSize.proportionalHeight(with: .verticalSpace)) {
                    globalSettingsButtonView(
                        .profile,
                        isSelected: state.isSelectedSetting(.profile)
                    )
                    globalSettingsButtonView(
                        .defaultNotebook,
                        isSelected: state.isSelectedSetting(.defaultNotebook)
                    )
                    globalSettingsButtonView(
                        .appSettings,
                        isSelected: state.isSelectedSetting(.appSettings)
                    )
                    globalSettingsButtonView(
                        .trash,
                        isSelected: state.isSelectedSetting(.trash)
                    )
                }
                .padding(.horizontal,
                         fixedWindowSize.proportionalWidth(with: .horizontalSpace))
                .padding(.bottom)
            }
            .frame(maxHeight: .infinity)
            .scrollBounceBehavior(.basedOnSize)
            
            Spacer()
            
            HStack(alignment: .center) {
                Text(Bundle.main.releaseAndBuildVersion ?? "")
                    .font(versionFont)
                    .foregroundColor(.colorTextPrimary)
            }
            .padding(.bottom, .verticalSpace)
        }
        .background(Color.colorBackgroundLightest)
        .onAppear() {
            state.onViewAppear(router: navigationRouter)
        }
        //.analyticsScreen(
         //   name: "Settings",
          //  extraParameters: [
            //    AnalyticsParameterScreenName: "\(type(of: self))",
               // AnalyticsParameterScreenClass: "\(type(of: self))"
           // ]
       // )
    }

    private func globalSettingsButtonView(_ type: GlobalSettingsOptions,
                                          isSelected: Bool = false) -> some View {
        GlobalSettingsButton(isSelected: isSelected,
                             type: type) { type in
            state.onSelectedSettingsOption(type)
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let horizontalSpace: CGFloat = 112
    static let verticalSpace: CGFloat = 56
}

// MARK: - View previews
struct GlobalSettingsView_Previews: PreviewProvider {
    static let state = GlobalSettingsState()
    
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            VStack {
                GlobalSettingsView(state: state)
                Spacer()
            }
            .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
