// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
//import Firebase

struct SettingsTrashView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: SettingsTrashState
    @State private var favoriteUrl: URL? = nil
    
    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold20
            case iPadSizes.big.rawValue...:
                return .bold22
            default:
                return .bold20
        }
    }
    
    // MARK: - Body View
    var body: some View {
        VStack(spacing: 30) {
            SettingsHeaderView(headerTitle: .trash) {
                state.onBackPressed()
            }
            
            VStack() {
                templatesHeader
                    .padding(.top, 40)
                    .padding(.horizontal)
                ScrollView(showsIndicators: false) {
                    VStack() {
                        if state.archives.isNotEmpty {
                            ForEach(state.archives, id: \.trashName) { archive in
                                trashButtonView(state: state,
                                                archive: archive)
                            }
                            .padding(.top, 40)
                        } else {
                            EmptyTrashView
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal)
                }
                .scrollBounceBehavior(.basedOnSize)

                if state.archives.isNotEmpty {
                    Spacer()

                    ActionButton(
                        data: ActionButtonData(
                            title: .settingsTrashButton.uppercased()
                        )
                    ) {
                        state.emptyTrashPressed()
                    }
                    .padding(.bottom)

                    Text(String(format: .settingsTrashEmptyTrashAfter,
                                "\(Constants.trashDaysToDelete)"))
                    .font(.regular12)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.bottom)
                }
            }
            .padding(.horizontal)
            .background(Color.white)
            .cornerRadius(20)
            .padding([.vertical, .horizontal],40)
            .shadow(color: .colorShadow, radius: 4)
        }
        .background(Color.colorBackgroundLightest)
        .onAppear() {
            state.onViewAppear(router: navigationRouter)
        }
        .messageBanner(
            show: $state.showMessageBanner,
            data: state.messageBannerData
        )
        .popup(isPresented: $state.showPopup) {
            switch state.popupType {
                case .removeTrash:
                    ConfirmationView(
                        message: .msgEmptyTrash,
                        actionCancelTitle: .cancel,
                        actionAcceptTitle: .settingsTrashButton,
                        onConfirmAccept: {
                            state.onConfirmEmptyTrash()
                        }
                    )

                case .removeTrashArchive(let archive):
                    switch archive.type {
                        case .file:
                            DeleteFileView(file: .init(name: archive.originalName,
                                                       url: archive.originalUrl,
                                                       type: archive.type,
                                                       fileType: archive.fileType ?? .unknown)) { _ in
                                state.onConfirmDelete(archive: archive)
                            }

                        case .folder:
                            DeleteFolderView(folder: .init(name: archive.originalName,
                                                           url: archive.originalUrl,
                                                           type: archive.type)) { _ in
                                state.onConfirmDelete(archive: archive)
                            }
                    }

                default:
                    EmptyView()
            }
        }
        //.analyticsScreen(
          //  name: "Settings - Trash",
           // extraParameters: [
             //   AnalyticsParameterScreenName: "\(type(of: self))",
              //  AnalyticsParameterScreenClass: "\(type(of: self))"
           // ]
      //  )
    }
    
    // MARK: - Private Views
    private var templatesHeader: some View {
        HStack(){
            Text(String.settingsTrashTitle.uppercased())
                .font(.regular18)
                .foregroundColor(.colorTextTabbar)
                .frame(maxWidth: .infinity, alignment: .leading) 
        }
    }
    
    private var EmptyTrashView: some View {
        VStack() {
            Image(systemName: "trash.circle.fill")
                .font(.largeTitle)
                .foregroundColor(.gray)
                .padding(.top)
            
            Text(String.settingsTrashNotFiles.uppercased())
                .font(titleFont)
                .foregroundColor(.colorTextTabbar)
                .multilineTextAlignment(.center)
                .padding(.top)
        }
    }
    
    private func trashButtonView(state: SettingsTrashState,
                                 archive: TrashArchive) -> some View {
        SettingsTrashButtons(
            archive: archive,
            onRestorePressed: {
                state.onRestoreArchive($0)
            }, onDeletePressed: {
                state.onDeleteArchive($0)
            }
        )
    }
}

struct SettingsTrashView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            VStack {
                SettingsTrashView(state: SettingsTrashState())
                Spacer()
            }
            .environmentObject(NavigationRouter(navStack: NavigationStackCompat()))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
