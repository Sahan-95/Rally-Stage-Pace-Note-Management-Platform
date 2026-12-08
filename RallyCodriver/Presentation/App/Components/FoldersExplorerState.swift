// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum FoldersExplorerType {
    case folder
    case file
    case rally
    case fileRC
}

@MainActor
class FoldersExplorerState: ObservableObject {
    // MARK: - Published properties
    @Published var isActionConfirmEnable: Bool = false

    // MARK: - Public properties
    var stateFolder: FoldersState
    var selectedArchive: (any ArchiveProtocol)?

    // MARK: - Private properties
    private var foldersOriginType: FolderOriginType
    private var foldersExplorerType: FoldersExplorerType
    private var foldersViewerType: FolderViewerType {
        switch foldersExplorerType {
            case .folder:
                return .selectFolder

            case .file:
                return .selectFile

            case .fileRC:
                return .selectFileRC

            case .rally:
                return .selectRally
        }
    }

    // MARK: - Initializers
    init(foldersOriginType: FolderOriginType,
         foldersExplorerType: FoldersExplorerType,
         defaultUrlFolder: URL? = nil) {
        self.foldersOriginType = foldersOriginType
        self.foldersExplorerType = foldersExplorerType

        stateFolder = .init(foldersOriginType: foldersOriginType,
                            foldersViewerType: .selectFolder)
        stateFolder = .init(
            foldersOriginType: foldersOriginType,
            foldersViewerType: foldersViewerType,
            defaultUrlFolder: defaultUrlFolder,
            onFolderOpen: onFolderOpen(_:_:),
            onFileOpen: onFileOpen(_:)
        )
    }

    // MARK: - Public functions
    func onViewAppear() {
    }

    // MARK: - Private functions
    private func onFolderOpen(_ folder: FolderData?, _ isValidFolder: Bool) {
        switch foldersExplorerType {
            case .folder, .rally:
                isActionConfirmEnable = (isValidFolder && folder != nil)
                selectedArchive = isValidFolder ? folder : nil

            default:
                break
        }
    }

    private func onFileOpen(_ file: FileData?) {
        switch foldersExplorerType {
            case .file, .fileRC:
                isActionConfirmEnable = file != nil
                selectedArchive = file

            default:
                break
        }
    }
}
