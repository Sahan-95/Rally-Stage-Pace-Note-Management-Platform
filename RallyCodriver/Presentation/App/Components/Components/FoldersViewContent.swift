// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
import UniformTypeIdentifiers

struct FoldersViewContent: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: FoldersState

    // MARK: - Private properties
    @State private var isNewActionsVisible = false
    @State private var importURLs: [URL] = []
    @State private var showSubscription: Bool = false
    @State private var showYoutubeVideoES: Bool = false
    @State private var showYoutubeVideoEN: Bool = false
    
#if RC_SUSCRIPTIONS
    @State private var validSubscription: Bool = false /// SubscriptionsView
#else
    @State private var validSubscription: Bool = true /// SubscriptionsView
#endif
    
    
    private let columns: [GridItem] = Array(repeating: .init(.flexible()), count: 4)

    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold22
            case iPadSizes.big.rawValue...:
                return .bold26
            default:
                return .bold22
        }
    }
    
    private var normalFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .regular14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .regular18
            case iPadSizes.big.rawValue...:
                return .regular20
            default:
                return .regular18
        }
    }

    private var componentBackgroundColor: Color {
        state.isHeaderAvailable ? .colorBackgroundGray : .clear
    }

    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            contentView
        }
    }

    // MARK: - Private views
    private var contentView: some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(Color.colorBackgroundGrayLight)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
            
            if state.archivesNavigationStack.count == 0 &&
                state.archives.count == 0 &&
                !state.isSearching &&
                state.firstLoadContentFinished &&
                !UserDefaults.standard.bool(forKey: UserDefaultsKey.cancelTutorial.rawValue)
            {
                noDataView()
            }
            else {
                dataView()
            }
        }
        .frame(maxWidth: .infinity)
        .frame(maxHeight: .infinity,
               alignment: .topLeading)
        .background(Color.white)
        .cornerRadius(.cornerRadius, corners: [.bottomLeft, .bottomRight])
        .sheet(isPresented: $showSubscription) {
            SubscriptionsView(state: SubscriptionsState())
            //    .interactiveDismissDisabled()
        }
#if RC_SUSCRIPTIONS
        .subscriptionStatusTask(for: Constants.skSubscriptionGrouptId) { taskState in
            if let value = taskState.value {
                validSubscription = !value
                    .filter { $0.state != .revoked && $0.state != .expired }
                    .isEmpty
            } else {
                validSubscription = false
            }
        }
#endif
    }

    private func noDataView() -> some View {
        VStack(alignment: .center) {
            VStack(alignment: .center) {
                VStack(alignment: .center) {
                    VStack(alignment: .center) {
                        Text(String.tutorialTitle)
                            .font(titleFont)
                            .foregroundColor(Color.colorPrimary)
                        
                        Text(String.tutorialDetail)
                            .font(normalFont)
                            .padding(.vertical, 30)
                            .padding(.horizontal, 40)
                            .multilineTextAlignment(.center)
                    }
                    
                    HStack(alignment: .center) {
                        ActionButton(
                            data: .init(
                                title: String.tutorialActionButton
                            ),
                            action: {
                                if Locale.current.language.languageCode == .spanish {
                                    showYoutubeVideoES.toggle()
                                }
                                else {
                                    showYoutubeVideoEN.toggle()
                                }
                            }
                        )
                        
                        ActionButton(
                            data: .init(
                                title: String.tutorialCancelActionButton
                            ),
                            action: {
                                UserDefaults.standard.set(true, forKey: UserDefaultsKey.cancelTutorial.rawValue)
                                state.onFolderNavigationRoot()
                            }
                        )
                    }
                }
            }
            .padding(.vertical, 32)
            .padding(.horizontal, 16)
            .frame(alignment: .center)
            .background(Color.white)
            .cornerRadius(8)
            .shadow(color: .colorShadow,
                    radius: 4)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
        .sheet(isPresented: $showYoutubeVideoES) {
            YoutubeView(webCodriverTutorial: Constants.webCodriverTutorialES)
        }
        .sheet(isPresented: $showYoutubeVideoEN) {
            YoutubeView(webCodriverTutorial: Constants.webCodriverTutorialEN)
        }
    }
    
    private func dataView() -> some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(state.archives.indices, id: \.self) { index in
                        let archive = state.archives[safe: index]
                        
                        switch archive {
                        case let folder as FolderData:
                            foldersView(folder)
                            
                        case let file as FileData:
                            filesView(file)
                            
                        default:
                            EmptyView().asAnyView
                        }
                    }
                }
                .padding()
                .padding(.bottom, 40)
            }
            .scrollBounceBehavior(.basedOnSize)
            
            if state.isActionOptionsAvailable {
                ActionButton(
                    data: ActionButtonData(
                        icon: .iconAdd,
                        squared: true
                    )
                ) {
                    if validSubscription {
                        isNewActionsVisible.toggle()
                    }
                    else {
                        showSubscription.toggle()
                    }
                }
                .padding()
                .popover(isPresented: $isNewActionsVisible,
                         arrowEdge: .trailing) { // aquí
                    VStack(spacing: .actionOptionsPadding) {
                        ForEach(state.actionNewOptions.indices,
                                id: \.self) { index in
                            let actionOption = state.actionNewOptions[index]
                            Button(action: {
                                isNewActionsVisible.toggle()
                                state.onActionNewOptionPressed(actionOption)
                            }, label: {
                                Text(actionOption.title)
                                    .font(.medium18)
                                    .foregroundColor(.colorTextTabbar)
                            })
                            
                            if state.actionNewOptions.count > 1 &&
                                index < state.actionNewOptions.count - 1 {
                                Divider()
                            }
                        }
                    }
                    .padding()
                }
            }
        }
    }
    
    private func foldersView(_ folder: FolderData) -> some View {
        switch state.folderType {
            case .year:
                return CellFolderContentView(
                    folder: folder,
                    isContextMenuAvailable: state.isFolderContextMenuAvailable,
                    isSelected: state.selectedFolder == folder,
                    contextMenuActions: state.folderMenuActions,
                    style: YearFolderViewStyle(mainWindowSize: fixedWindowSize),
                    contentView: {
                        YearFolderView(folder: folder)
                    },
                    onTapped: { state.onFolderTapped($0) },
                    onMenuOptionTapped: { state.onFolderActionPressed($0, $1) }
                ).asAnyView

            case .championship:
                return CellFolderContentView(
                    folder: folder,
                    isContextMenuAvailable: state.isFolderContextMenuAvailable,
                    isSelected: state.selectedFolder == folder,
                    contextMenuActions: state.folderMenuActions,
                    style: ChampionshipFolderViewStyle(mainWindowSize: fixedWindowSize),
                    contentView: {
                        ChampionshipFolderView(folder: folder)
                    },
                    onTapped: { state.onFolderTapped($0) },
                    onMenuOptionTapped: { state.onFolderActionPressed($0, $1) }
                ).asAnyView

            case .rally:
                return CellFolderContentView(
                    folder: folder,
                    isContextMenuAvailable: state.isFolderContextMenuAvailable,
                    isSelected: state.selectedFolder == folder,
                    contextMenuActions: state.folderMenuActions,
                    style: RallyFolderViewStyle(mainWindowSize: fixedWindowSize),
                    contentView: {
                        RallyFolderView(folder: folder,
                                        isSelected: state.selectedFolder == folder)
                    },
                    onTapped: { state.onFolderTapped($0) },
                    onMenuOptionTapped: { state.onFolderActionPressed($0, $1) }
                ).asAnyView

            case .folder:
                return CellFolderContentView(
                    folder: folder,
                    isContextMenuAvailable: state.isFolderContextMenuAvailable,
                    isSelected: state.selectedFolder == folder,
                    contextMenuActions: state.folderMenuActions,
                    style: CellFolderViewStyle(mainWindowSize: fixedWindowSize),
                    contentView: {
                        CellFolderView(folder: folder)
                    },
                    onTapped: { state.onFolderTapped($0) },
                    onMenuOptionTapped: { state.onFolderActionPressed($0, $1) }
                ).asAnyView

            default:
                return EmptyView().asAnyView
        }
    }

    private func filesView(_ file: FileData) -> some View {
        CellFileView(
            file: file,
            isContextMenuAvailable: state.isFileContextMenuAvailable,
            isSelected: state.selectedFile == file,
            onTapped: { state.onFileTapped($0) },
            onMenuOptionTapped:  { state.onFileActionPressed($0, $1) }
        ).asAnyView
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 500
    static let cornerRadius: CGFloat = 8
    static let actionOptionsPadding: CGFloat = 16
}

// MARK: - View Previews
struct FoldersViewContent_Previews: PreviewProvider {
    static private let state = FoldersState(foldersOriginType: .codriver,
                                            foldersViewerType: .viewer)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                FoldersViewContent(state: state)
                    .frame(maxHeight: .infinity,
                           alignment: .top)
                    .padding(20)
            }
            .environmentObject(NavigationRouter(navStack: .init()))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

