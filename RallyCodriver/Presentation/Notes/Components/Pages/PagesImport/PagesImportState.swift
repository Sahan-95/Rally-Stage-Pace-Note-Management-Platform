// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import PencilKit

@MainActor
final class PagesImportState: ObservableObject {
    // MARK: - Private properties
    @Injected var getDocumentDataUseCase: GetDocumentDataUseCaseProtocol
    
    // MARK: - Public properties
    @Published var canvases: [CanvasViewData] = .init()
    @Published var selectedCanvases: [Int] = .init()
    @Published var showMessageBanner: Bool = false
    @Published var messageBannerData: MessageBannerView.BannerData?
    
    var foldersState: FoldersState = .init(foldersOriginType: .codriver, foldersViewerType: .selectFileRC)
    
    var isSelectedAll: Bool {
        selectedCanvases.count == canvases.count && selectedCanvases.count != 0
    }
    
    var isFileSelected: Bool {
        canvases.isNotEmpty
    }
    
    var toImport: [CanvasViewData] {
        selectedCanvases.sorted().compactMap { canvases[$0] }
    }
    
    
    init() {
        self.foldersState = FoldersState(
            foldersOriginType: .codriver,
            foldersViewerType: .selectFileRC,
            onFileOpen: onFileOpen(_:)
        )
    }
    
    private func onFileOpen(_ fileData: FileData?) {
        guard let fileData = fileData else { return }
        selectedCanvases = []
        Task { [weak self] in
            guard let document = await self?.getDocumentDataUseCase.document(for: fileData.url) else {
                return
            }
            
            if document.settingsData?.modeN.orientation != .portrait {
                self?.showMessage(.init(title: .alertTitle,
                                       detail: .msgImportPagesFromOrientationWarning,
                                       type: .info))
                
                self?.canvases = []
            }
            else {
                self?.canvases = document.noteData?.canvases.map {
                    CanvasViewData(
                        id: UUID(),
                        canvasRendition: (try? PKDrawing(data: $0.data)) ?? PKDrawing(),
                        canvasImage: $0.image ?? Data(),
                        iconStamps: $0.iconStamps ?? [],
                        splitActions: SplitActions(
                            removeSplit: { id in },
                            addSplit: { pageId, touchPoint in },
                            moveSplit: { split, pageId, touchPoint in },
                            isAddSplitTapped: { false }
                        )
                    )
                } ?? []
            }
        }
    }
    
    // MARK: - Public functions
    func selectAll() {
        selectedCanvases.removeAll()
        selectedCanvases = Array(0...(canvases.count - 1))
    }
    
    func deselectAll() {
        selectedCanvases = []
    }
    
    // MARK: - Private functions
    private func showMessage(_ data: MessageBannerView.BannerData) {
        messageBannerData = data
        showMessageBanner = true
    }
}
