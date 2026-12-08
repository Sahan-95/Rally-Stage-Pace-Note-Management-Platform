// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
//import Firebase

struct CodriverProfileView: View {
    @EnvironmentObject private var navigationRouter: NavigationRouter

    // MARK: - View objects
    @ObservedObject var state: CodriverProfileState

    // MARK: - Body View
    var body: some View {
        VStack() {
            SettingsHeaderView(headerTitle: .profile) {
                state.onBack()
            }

            VStack(spacing: 40) {
                VStack(spacing: 20) {
                    HStack(spacing: 16) {
                        TextFieldView(
                            text: $state.name,
                            placeholder: .fieldCodriverName.capitalized,
                            fieldDescription: .name.capitalized,
                            fieldError: state.nameError,
                            charactersLimit: Constants.charactersProfileLimit
                        )
                        .frame(maxWidth: .infinity)

                        TextFieldView(
                            text: $state.lastName,
                            placeholder: .fieldCodriverLastName.capitalized,
                            fieldDescription: .lastName.capitalized,
                            fieldError: state.lastNameError,
                            charactersLimit: Constants.charactersProfileLimit
                        )
                        .frame(maxWidth: .infinity)
                    }

                    HStack(spacing: 16) {
                        TextFieldView(
                            text: $state.nickName,
                            placeholder: .fieldCodriverNickname.capitalized,
                            fieldDescription: .fieldCodriverNickname.capitalized,
                            fieldError: state.nickNameError,
                            charactersLimit: Constants.charactersProfileLimit
                        )
                        .frame(maxWidth: .infinity)

                        BirthDatePickerView(
                            selectedBirthDate: $state.selectedBirthDate
                        )
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity,
                       alignment: .top)
                .background(Color.white)
                .cornerRadius(8)
                .shadow(color: .colorShadow,
                        radius: 4)

                GeometryReader { geometryProxy in
                    HStack(spacing: 16) {
                        Text(String.codriverLogo)
                            .font(.medium22)
                            .foregroundColor(.colorTextTabbar)

                        Spacer()

                        ButtonCodriverLogo(logoURL: $state.codriverLogo, 
                                           logoUpdate: $state.codriverLogoUpdate)
                        {
                            state.onLogoChange($0)
                        } logoChanged: {
                            state.onLogoChange($0)
                        } logoRemoved: {
                            state.onLogoRemoveActionPressed()
                        }
                        .frame(width: geometryProxy.size.width / 2)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .cornerRadius(8)
                    .shadow(color: .colorShadow,
                            radius: 4)
                }

                Spacer()

                SaveProfileButton() {
                    state.onSaveProfilePressed()
                }
                .padding(.bottom, 32)
            }
            .padding(.top, 32)
            .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
        .background(Color.colorBackgroundLightest)
        .onAppear() {
            state.onViewAppear(router: navigationRouter)
        }
        .ignoresSafeArea(.keyboard)
        .messageBanner(show: $state.showMessageBanner,
                       data: state.messageBannerData)
       // .analyticsScreen(
           // name: "Settings - Profile",
           // extraParameters: [
              //  AnalyticsParameterScreenName: "\(type(of: self))",
              //  AnalyticsParameterScreenClass: "\(type(of: self))"
          //  ]
       // )
    }
}

struct CodriverProfileView_Previews: PreviewProvider {
    static let state = CodriverProfileState()
    static let headerState = SettingsTemplateState()
    
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    CodriverProfileView(state: state)
                    Spacer()
                }
                .environmentObject(
                    NavigationRouter(navStack: .init())
                )
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
