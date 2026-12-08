// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
//import Firebase

struct CodriverContactView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: CodriverContactState

    // MARK: - Body View
    var body: some View {
        VStack() {
            SettingsHeaderView(headerTitle: .codriverApp) {
                state.onBack()
            }

            VStack(spacing: 20) {
                HStack(spacing: .itemsPadding) {
                    Button {
                        state.onRallyCodriverWebPressed()
                    } label: {
                        VStack(alignment: .center, spacing: 20) {
                            HStack {
                                Image.imageLogoColor
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: .logoHeight)
                                    .padding(.leading)
                            }

                            Text(String.website)
                                .font(.bold18)
                                .foregroundColor(.colorPrimary)
                        }
                        .padding(.horizontal)
                    }

                    Spacer()

                    VStack (spacing: .itemsPadding) {
                        contactButtonView(
                            .userManual,
                            isSelected: state.isSelectedOption(.userManual)
                        )

                        contactButtonView(
                            .privacyPolicy,
                            isSelected: state.isSelectedOption(.privacyPolicy)
                        )

                        contactButtonView(
                            .legalTermns,
                            isSelected: state.isSelectedOption(.legalTermns)
                        )
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity,
                       alignment: .top)
                .background(Color.white)
                .cornerRadius(8)
                .shadow(color: .colorShadow,
                        radius: 4)

                HStack(alignment: .center, spacing: .itemsPadding) {
                    Text(String.contactEmail)
                        .font(.bold18)
                        .foregroundColor(.colorTextTabbar) +
                    Text(Constants.emailCodriverContact)
                        .font(.regular18)
                        .foregroundColor(.colorPrimary)

                    Spacer()

                    ActionButton(data: .init(title: .sendEmail,
                                             icon: .iconSend)) {
                        state.onSendMailPressed()
                    }
                    .frame(height: .sendHeight)
                }
                .padding(.vertical, 32)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity,
                       alignment: .center)
                .background(Color.white)
                .cornerRadius(8)
                .shadow(color: .colorShadow,
                        radius: 4)
            }
            .padding(.top, 32)
            .padding(.horizontal, 32)
        }
        .background(Color.colorBackgroundLightest)
        .onAppear() {
            state.onViewAppear(router: navigationRouter)
        }
        //.analyticsScreen(
         //   name: "Settings - Contact",
           // extraParameters: [
            //    AnalyticsParameterScreenName: "\(type(of: self))",
              //  AnalyticsParameterScreenClass: "\(type(of: self))"
           // ]
       // )
    }
    
    private func contactButtonView(_ type: ContactOptions,
                                   isSelected: Bool = false) -> some View {
        CodriverContactButton(isSelected: isSelected,
                              type: type) { type in
            state.onSelectedContactOption(type)
        }
    }
    
    private func emailButtonView(_ type: ContactOptions,
                                 isSelected: Bool = false) -> some View {
        CodriverContactButton(isSelected: isSelected,
                              type: type) { type in
            state.onSendMailPressed()
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let logoHeight: CGFloat = 100
    static let itemsPadding: CGFloat = 20
    static let titlePadding: CGFloat = 16
    static let cornerRadius: CGFloat = 8
    static let sendHeight: CGFloat = 50
}

struct CodriverContactView_Previews: PreviewProvider {
    static let state = CodriverContactState()
    static let headerState = SettingsTemplateState()
    
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    CodriverContactView(state: state)
                    Spacer()
                }
                .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

