// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
import UniformTypeIdentifiers

struct FoldersView: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @EnvironmentObject private var cloudManager: CloudManager
    @ObservedObject var state: FoldersState
    
    // MARK: - State for alert
    @State private var showOverwriteAlert: Bool = false
    @State private var overwriteAction: (() -> Void)? = nil
    @State private var fileToOverwrite: FileData? = nil
    @State private var folderToOverwrite: FolderData? = nil
    @State private var imageUrl: URL?
    
    // MARK: - Private properties
    private var componentBackgroundColor: Color {
        state.isHeaderAvailable ? .colorBackgroundGray : .clear
    }

    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FoldersViewHeader(state: state)
            FoldersViewContent(state: state)
        }
        .onAppear() {
            state.onViewAppear(router: navigationRouter)
            state.requestOverwriteConfirmation = { completion in
                requestOverwriteConfirmation(completion: completion)
            }
        }
        .onDisappear {
            state.onViewDisappear()
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, .componentPadding)
        .padding(.horizontal, .componentPadding)
        .background(componentBackgroundColor)
        .cornerRadius(.cornerRadius)
        .messageBanner(show: $state.showMessageBanner,
                       data: state.messageBannerData)
        .onChange(of: state.showPdf) { newValue in
            if let url = state.fileToOpen?.url {
                openPDFfile(documentUrl: url)
                state.showPdf = false
            }
        }
        .fullScreenCover(
            isPresented: $state.showImage,
            content: {
                if let url = state.fileToOpen?.url {
                    if let imageUrl = imageUrl {
                        ZoomableImageView(title: state.fileToOpen?.nameWithoutExtension,
                                          image: imageUrl)
                    } else {
                        ProgressView("Loading...")
                            .onAppear {
                                loadImage(documentUrl: url)
                            }
                    }
                }
            }
        )
        .popup(isPresented: $state.showPopup) {
            popUpView()
        }
        .popup(isPresented: $showOverwriteAlert) {
            if ((fileToOverwrite) != nil) {
                OverwriteFileView(file: fileToOverwrite) { file, folder in
                    overwriteAction?()
                }.asAnyView
            }
            else if ((folderToOverwrite) != nil) {
                OverwriteFileView(folder: folderToOverwrite) { file, folder in
                    overwriteAction?()
                }.asAnyView
            }
        }
        /*
        .alert(Text(String.confirm), isPresented: $showOverwriteAlert) {
            Button(String.cancel) {}
            Button(String.overwrite) {
                overwriteAction?()
            }
        } message: {
            Text(String.documentOverwriteConfirm)
        }*/
        .sheet(isPresented: $state.showImportFiles) {
            FolderPickerView(allowsMultipleSelection: true) {
                state.onImportFilesSelected($0)
            }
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
        .overlay() {
            if state.showLoadingContent {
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
    }
    
    // MARK: - Private
    private func openPDFfile(documentUrl: URL) {
    
        Task {
            let url = try await cloudManager.absoluteCloudPath(documentUrl)
            
            guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return }
            components.scheme = "shareddocuments"
            guard let newURL = components.url else { return }
            
            if UIApplication.shared.canOpenURL(newURL) {
                await UIApplication.shared.open(newURL)
            }
        }
    }
    
    private func loadImage(documentUrl: URL) {
        Task {
            do {
                let url = try await cloudManager.absoluteCloudPath(documentUrl)
                DispatchQueue.main.async {
                    self.imageUrl = url
                }
            } catch {
                print("Failed to load image: \(error)")
            }
        }
    }
    
    private func requestOverwriteConfirmation(completion: @escaping (Bool) -> Void) {
        DispatchQueue.main.async {
            self.showOverwriteAlert = true
            self.overwriteAction = {
                completion(true)
            }
        }
    }
    
    // MARK: - Private views
    private func popUpView() -> some View {
        switch state.popupType {
            case .folderCreate:
                CreateFolderView { folderName in
                    state.onConfirmCreate(folder: folderName)
                }.asAnyView

            case .folderYearCreate:
                CreateYearFolderView { folderName in
                    state.onConfirmCreate(folder: folderName)
                }.asAnyView

            case .selectSettingsTemplate:
                CreateDocumentView(
                    settings: state.availableSettings
                ) { settingsSelected in
                    state.onCreateNewDocumentConfirm(with: settingsSelected)
                }.asAnyView

            case .folderRename(let folder):
                RenameArchiveView(
                    archive: folder,
                    validation: .regexFolderName
                ) {
                    state.onConfirmRename(archive: $0, to: $1)
                }.asAnyView

            case .folderCopy(let folder):
                FoldersExplorerView(
                    state: .init(foldersOriginType: state.foldersOriginType,
                                 foldersExplorerType: .folder,
                                 defaultUrlFolder: folder.url.deletingLastPathComponent()),
                    viewTitle: String.init(format: .foldersPopupCopyFolderTitle,
                                           folder.name.uppercased()),
                    actionTitle: String.copyTo
                ) { folderDestination in
                    folderToOverwrite = folder
                    fileToOverwrite = nil
                    state.onConfirmCopy(archive: folder,
                                        to: folderDestination,
                                        overwrite: true)
                }.asAnyView

            case .folderMove(let folder):
                FoldersExplorerView(
                    state: .init(foldersOriginType: state.foldersOriginType,
                                 foldersExplorerType: .folder,
                                 defaultUrlFolder: folder.url.deletingLastPathComponent()),
                    viewTitle: String.init(format: .foldersPopupMoveFolderTitle,
                                           folder.name.uppercased()),
                    actionTitle: String.moveTo
                ) { folderDestination in
                    folderToOverwrite = folder
                    fileToOverwrite = nil
                    state.onConfirmMove(archive: folder,
                                        to: folderDestination,
                                        overwrite: true)
                }.asAnyView

            case .folderDelete(let folder):
                DeleteFolderView(folder: folder) { folderDeleted in
                    state.onConfirmDelete(folder: folderDeleted)
                }.asAnyView

            case .fileRename(let file, let validation):
                RenameArchiveView(
                    archive: file,
                    validation: validation
                ) {
                    state.onConfirmRename(archive: $0, to: $1)
                }.asAnyView

            case .fileCopy(let file):
                FoldersExplorerView(
                    state: .init(foldersOriginType: state.foldersOriginType,
                                 foldersExplorerType: .folder,
                                 defaultUrlFolder: file.url),
                    viewTitle: String.init(format: .foldersPopupCopyFileTitle,
                                           file.nameWithoutExtension.uppercased()),
                    actionTitle: String.copyTo
                ) { folderDestination in
                    fileToOverwrite = file
                    folderToOverwrite = nil
                    state.onConfirmCopy(archive: file,
                                        to: folderDestination, 
                                        overwrite: true)
                }.asAnyView

            case .fileMove(let file):
                FoldersExplorerView(
                    state: .init(foldersOriginType: state.foldersOriginType,
                                 foldersExplorerType: .folder,
                                 defaultUrlFolder: file.url),
                    viewTitle: String.init(format: .foldersPopupMoveFileTitle,
                                           file.nameWithoutExtension.uppercased()),
                    actionTitle: String.moveTo
                ) { folderDestination in
                    fileToOverwrite = file
                    folderToOverwrite = nil
                    state.onConfirmMove(archive: file,
                                        to: folderDestination,
                                        overwrite: true)
                }.asAnyView

            case .fileDelete(let file):
                DeleteFileView(file: file) { fileDeleted in
                    state.onConfirmDelete(file: fileDeleted)
                }.asAnyView

            case .filesImport(let rootFolderURL, let filesUrls):
                FoldersExplorerView(
                    state: .init(foldersOriginType: state.foldersOriginType,
                                 foldersExplorerType: .folder,
                                 defaultUrlFolder: rootFolderURL),
                    viewTitle: .foldersPopupImportTitle,
                    actionTitle: String.importTo
                ) { folderDestination in
                    state.onImportConfirm(files: filesUrls,
                                          to: folderDestination?.url)
                }.asAnyView
            
            default:
                EmptyView().asAnyView
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentPadding: CGFloat = 2
    static let cornerRadius: CGFloat = 8
}

// MARK: - Private extension String
private extension String {
    static let loadingAnimation: String = "loading"
}

// MARK: - View Previews
struct FoldersView_Previews: PreviewProvider {
    static private let state = FoldersState(foldersOriginType: .codriver,
                                            foldersViewerType: .viewer)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                FoldersView(state: state)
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

