// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
//import Firebase

struct SettingsView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: SettingsState

    // MARK: - Private properties
    private var showMessageBanner: Binding<Bool> {
        .init(get: { state.showMessageBanner },
              set: { state.showMessageBanner($0) })
    }

    // MARK: - View body
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                NoteSettingsHeaderView(state: state)
                
                VStack(spacing: 0) {
                    if state.canEditSettingsTitle {
                        fieldSettingsName
                    }
                    
                    ModeSelectorView(notesModeSelected: $state.notesModeSelected)
                        .onChange(of: state.notesModeSelected) { newValue in
                            state.onNotesModeSelected()
                        }
                    
                    HStack(alignment: .top, spacing: 0) {
                        SettingsConfigurationView(state: state)
                        SettingsPreviewView(state: state)
                    }
                    .padding(.top)
                }
                .background(Color.white)
                .cornerRadius(.cornerRadius)
                .padding(.vertical)
                .padding(.horizontal, .horizontalPadding)
                .shadow(color: .colorShadow, radius: .shadowRadius)
            }
            .onAppear() {
                state.onViewAppear(router: navigationRouter)
            }
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
            .background(Color.colorBackgroundLightest)
            .messageBanner(show: showMessageBanner,
                           data: state.messageBannerData)
            .ignoresSafeArea(.keyboard)
            //.analyticsScreen(
              //  name: "Note - Settings",
               // extraParameters: [
                  //  AnalyticsParameterScreenName: "\(type(of: self))",
                  //  AnalyticsParameterScreenClass: "\(type(of: self))"
               // ]
           // )
            .popup(isPresented: $state.showTemplateNameTextView) {
                NameTemplateSettingsView(state: state)
            }
        }
    }

    // MARK: - Private views
    private var fieldSettingsName: some View {
        TextFieldView(text: $state.settingsTitle,
                      placeholder: .settingsNamePlaceholder,
                      fieldDescription: .settingsNamePlaceholder,
                      textAutocapitalization: .sentences,
                      fieldError: state.settingsNameError,
                      charactersLimit: Constants.charactersFilenameLimit)
        .padding()
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let horizontalPadding: CGFloat = 20
    static let cornerRadius: CGFloat = 16
    static let shadowRadius: CGFloat = 4
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    SettingsView(state: SettingsState(settingsType: .fromGlobal))
                        .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
                    Spacer()
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
