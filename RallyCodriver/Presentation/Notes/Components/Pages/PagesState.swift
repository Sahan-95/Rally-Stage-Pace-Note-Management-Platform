// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import UIKit

@MainActor
class PagesState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var saveDocumentUseCase: SaveDocumentUseCaseProtocol
    @Injected private var getSettingsDocument: GetSettingsUseCaseProtocol
    
    // MARK: - PUBLISHED PROPERTIES -
    @Published var temporaryCanvases: [CanvasViewData] = .init()
    @Published var markedPage: UUID = .init()
    @Published var selectedPages: [Int] = .init()
    @Published var currentPage: CanvasViewData?
    @Published var changedView = false
    @Published var showUndoRedo = true
    @Published var isRedoEnabled = false
    @Published var isUndoEnabled = false
    @Published var showOnlyPageAlert = false
    @Published var showImportPagesOrientationAlert = false
    @Published var showImportImagesOrientationAlert = false
    @Published var showZoomOrientationAlert = false
    @Published var showGridSelection = false
    @Published var showImportPages = false
    @Published var showImportImages = false
    @Published var showZoomIn = false
    @Published var showZoomOut = false
    @Published var showFixConfirmation: Bool = false
    @Published var isSelecting = false
    @Published var isFixing = false
    @Published var goBack = false
    @Published var imageToImport: URL?
    @Published var canvasState: CanvasState?

    
    // MARK: - PRIVATE PROPERTIES -
    private var document: DocumentData?
    //private var canvasState: CanvasState?
    private var undoManager: UndoManager?
    private var isUndoRedoStateChanged = false
    private var isUndoRedoStateInit = false
    private var observers: [NSObjectProtocol] = []
    

    // MARK: - PUBLIC FUNCTIONS -
    func onAppear(
        document: DocumentData,
        canvasState: CanvasState,
        currentCanvases: [CanvasViewData],
        currentPage: UUID?,
        undoManager: UndoManager?
    ) {
        self.document = document
        self.canvasState = canvasState
        self.undoManager = undoManager
                
        temporaryCanvases = currentCanvases.map { $0.copy() }
        markedPage = currentPage ?? temporaryCanvases.first?.id ?? .init()

        selectedPages.append(pageIndex(by: markedPage))
        
        undoManagerObservers()
    }

    func onBack() {
        // Canvas
        canvasState?.updateCanvasesPages(
            with: temporaryCanvases,
            for: markedPage
        )
        
        observers.forEach {
            NotificationCenter.default.removeObserver($0)
        }
        observers.removeAll()
        
        goBack = true
    }

    func onConfirmFixTools() {
        isFixing = true;
        showFixConfirmation = false;
    }
    
    func onModeSelection(isOn: Bool) {
        if isOn {
            selectedPages = []
        } else {
            updateMarkedPageSelectedIndex()
        }
    }
    
    func onImport(importPosition: ImportPosition, toImport: [CanvasViewData]) {
        undoManager?.beginUndoGrouping()
        switch importPosition {
            case .first(var index), .last(var index), .index(var index):
                toImport.forEach {
                    importNewPage(
                        from: $0,
                        position: index
                    )
                    index += 1
                }

            if let firstId = temporaryCanvases.first?.id {
                markedPage = firstId
            }
            updateMarkedPageSelectedIndex()
            showUndoRedo = true
        }
        undoManager?.endUndoGrouping()
    }

    func onDelete() {
        if selectedPages.count != temporaryCanvases.count {
            if selectedPages.isNotEmpty {
                let selectedCanvasIndex = pageIndex(by: markedPage)
                undoManager?.beginUndoGrouping()
                selectedPages.sorted(by: >).forEach {
                    if temporaryCanvases.count > $0 {
                        guard let page = temporaryCanvases[safe: $0] else { return }
                        let index = pageIndex(by: page.id)
                        onDeletePage(index: index)
                    }
                }
                undoManager?.endUndoGrouping()

                markedPage = temporaryCanvases.last?.id ?? .init()
                selectedPages = []
                selectedPages.append(pageIndex(by: markedPage))
                
                updateMarkedPage(removing: selectedPages, selectedCanvasIndex: selectedCanvasIndex)
                showUndoRedo = true
            }
        } else {
            showOnlyPageAlert.toggle()
        }
    }

    func onCopy(importPosition: ImportPosition) {
        if selectedPages.isNotEmpty {
            let temporaryCanvases = temporaryCanvases
            
            undoManager?.beginUndoGrouping()
            switch importPosition {
            case .first(var index), .last(var index), .index(var index):
                for pageIndex in selectedPages.sorted(by: <) {
                    importNewPage(
                        from: temporaryCanvases[pageIndex],
                        position: index
                    )
                    index += 1
                }
            }
            undoManager?.endUndoGrouping()

            markedPage = temporaryCanvases.last?.id ?? .init()
            selectedPages = []
            selectedPages.append(pageIndex(by: markedPage))
            
            updateMarkedPageSelectedIndex()
            showUndoRedo = true
        }
    }

    func changePagePosition(from: Int, to: Int) {
        self.temporaryCanvases.move(fromOffsets: IndexSet(integer: from),
                                    toOffset: to > from ? to + 1 : to)
        
        undoManager?.registerUndo(withTarget: self, handler: { _ in
            self.temporaryCanvases.move(fromOffsets: IndexSet(integer: to),
                                        toOffset: from > to ? from + 1 : from)
            
            self.undoManager?.registerUndo(withTarget: self, handler: { _ in
                self.changePagePosition(from: from, to: to)
            })
        })
    }
    
    func addPage() {
        onAddPage(at: temporaryCanvases.count)
    }

    func onPageSelected(canvas: CanvasViewData, index: Int) {
        if isSelecting {
            if selectedPages.contains(index) {
                selectedPages.removeAll { $0 == index }
            } else {
                selectedPages.append(index)
            }
        } else {
            if markedPage == canvas.id {
                onBack()
            } else {
                markedPage = canvas.id
                if !isSelecting {
                    selectedPages.removeAll()
                    selectedPages.append(index)
                }
            }
        }
    }

    func onCleanPage(index: Int) {
        if let canvasToClean = temporaryCanvases[safe: index] {
            let canvasRendition = canvasToClean.canvasRendition
            let canvasImage = canvasToClean.canvasImage
            
            canvasToClean.canvasRendition = .init()
            canvasToClean.canvasImage = .init()
            
            undoManager?.registerUndo(withTarget: self, handler: { _ in
                canvasToClean.canvasRendition = canvasRendition
                canvasToClean.canvasImage = canvasImage
                
                self.undoManager?.registerUndo(withTarget: self, handler: { _ in
                    self.onCleanPage(index: index)
                })
            })
            
            showUndoRedo = true
        }
    }

    func onAddPage(at index: Int) {
        guard let page = getNewPage() else { return }
        self.temporaryCanvases.insert(page, at: index)
        
        undoManager?.registerUndo(withTarget: self, handler: { _ in
            self.temporaryCanvases.remove(at: index)
            
            self.undoManager?.registerUndo(withTarget: self, handler: { _ in
                self.onAddPage(at: index)
            })
        })
        
        updateMarkedPageSelectedIndex()
        showUndoRedo = true
    }

    func onDeletePage(index: Int) {
        if temporaryCanvases.count > 1 {
            guard let page = temporaryCanvases[safe: index] else { return }
            let selectedCanvasIndex = pageIndex(by: markedPage)
            
            temporaryCanvases.remove(at: index)
            
            undoManager?.registerUndo(withTarget: self, handler: { _ in
                self.temporaryCanvases.insert(page, at: index)
                
                self.undoManager?.registerUndo(withTarget: self, handler: { _ in
                    self.onDeletePage(index: index)
                })
            })

            updateMarkedPage(removing: [index], selectedCanvasIndex: selectedCanvasIndex)
            showUndoRedo = true
        } else {
            showOnlyPageAlert.toggle()
        }
    }

    func onUndo() {
        undoManager?.undo()
    }
    
    func onRedo() {
        undoManager?.redo()
    }
    
    func onZoomIn() {
        temporaryCanvases.forEach {
            $0.scale(factor: 0.95)
        }
        
        undoManager?.registerUndo(withTarget: self, handler: { _ in
            self.temporaryCanvases.forEach {
                $0.scale(factor: 1.05)
            }
            
            self.undoManager?.registerUndo(withTarget: self, handler: { _ in
                self.onZoomIn()
            })
        })
    }
    
    func onZoomOut() {
        temporaryCanvases.forEach {
            $0.scale(factor: 1.05)
        }
        
        undoManager?.registerUndo(withTarget: self, handler: { _ in
            self.temporaryCanvases.forEach {
                $0.scale(factor: 0.95)
            }
            
            self.undoManager?.registerUndo(withTarget: self, handler: { _ in
                self.onZoomOut()
            })
        })
    }
    
    func isDocumentPortrait() -> Bool {
        return document?.settingsData?.modeN.orientation == .portrait &&
        document?.settingsData?.modeR.orientation == .portrait
    }
    
    // MARK: - PRIVATE FUNCTIONS -
    private func pageIndex(by id: UUID) -> Int {
        temporaryCanvases.firstIndex { $0.id == id } ?? 0
    }

    private func updateMarkedPageSelectedIndex() {
        selectedPages = [pageIndex(by: markedPage)]
    }

    private func updateMarkedPage(removing pagesRemoved: [Int], selectedCanvasIndex: Int) {
        if pagesRemoved.contains(selectedCanvasIndex) {
            if selectedCanvasIndex >= (temporaryCanvases.count - 1), let lastId = temporaryCanvases.last?.id {
                markedPage = lastId
            } else if let selectedCanvasId = temporaryCanvases[safe: selectedCanvasIndex]?.id {
                markedPage = selectedCanvasId
            } else if let firstId = temporaryCanvases.first?.id {
                markedPage = firstId
            }

            updateMarkedPageSelectedIndex()
        }
    }

    private func getNewPage() -> CanvasViewData? {
        if let canvasState {
            .init(
                id: UUID(),
                canvasRendition: .init(),
                canvasImage: Data(),
                splitActions: .init(
                    removeSplit: canvasState.removeSplit(id:),
                    addSplit: canvasState.addSplit(pageId:touchPoint:),
                    moveSplit: canvasState.moveSplit(split:pageId:touchPoint:),
                    isAddSplitTapped: { canvasState.isAddSplitTapped }
                )
            )
        } else {
            nil
        }
    }

    private func importNewPage(from: CanvasViewData, position: Int) {
        if let canvasState {
            
            let image = UIImage(data: from.canvasImage)
            let imageCompressData = image?.compressTo(200) ?? Data()
            
            temporaryCanvases.insert(
                .init(
                    id: .init(),
                    canvasRendition: from.canvasRendition,
                    canvasImage: imageCompressData,
                    splitActions: .init(
                        removeSplit: canvasState.removeSplit(id:),
                        addSplit: canvasState.addSplit(pageId:touchPoint:),
                        moveSplit: canvasState.moveSplit(split:pageId:touchPoint:),
                        isAddSplitTapped: { canvasState.isAddSplitTapped }
                    )
                ),
                at: position
            )
            
            undoManager?.registerUndo(withTarget: self, handler: { _ in
                self.temporaryCanvases.remove(at: position)
                
                self.undoManager?.registerUndo(withTarget: self, handler: { _ in
                    self.importNewPage(from: from, position: position)
                })
            })
        }
    }
    
    // MARK: - Undo Manager -
    private func undoManagerObservers() {
        let undoCheckpointObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NSUndoManagerCheckpoint,
            object: nil,
            queue: nil) { notification in
                DispatchQueue.main.async { [weak self] in
                    self?.updateUndoCheckPoint()
                }
            }
        observers.append(undoCheckpointObserver)

        let undoChangeObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NSUndoManagerWillUndoChange,
            object: nil,
            queue: nil) { notification in
                DispatchQueue.main.async { [weak self] in
                    self?.updateUndoState()
                }
            }
        observers.append(undoChangeObserver)

        let redoChangeObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NSUndoManagerWillRedoChange,
            object: nil,
            queue: nil) { notification in
                DispatchQueue.main.async { [weak self] in
                    self?.updateRedoState()
                }
            }
        observers.append(redoChangeObserver)
        
        let closeUndoGroupChangeObserver = NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NSUndoManagerDidCloseUndoGroup,
            object: nil,
            queue: nil) { notification in
                DispatchQueue.main.async { [weak self] in
                    self?.closeUndoGroupChange()
                }
            }
        observers.append(closeUndoGroupChangeObserver)

        //updateRedoState()
    }
    
    private func updateUndoCheckPoint() {
        if !isUndoRedoStateChanged || !isUndoRedoStateInit {
            isUndoRedoStateInit = true
            isUndoRedoStateChanged = true
            
            let canUndo = undoManager?.canUndo ?? false
            let canRedo = undoManager?.canRedo ?? false
            
            if (isUndoEnabled != canUndo) ||
                (isRedoEnabled != canRedo) {
                
                isUndoEnabled = canUndo
                isRedoEnabled = canRedo
                
                print("- UNDO", isUndoEnabled)
                print("- REDO", isRedoEnabled)
            }
            
            print("**")
        }
    }

    private func updateUndoState() {
        isUndoRedoStateChanged = false;
        isUndoEnabled = undoManager?.canUndo ?? false
        
        print("* UNDO", isUndoEnabled)
        
        updateRedoState()
    }

    private func updateRedoState() {
        isUndoRedoStateChanged = false;
        isRedoEnabled = undoManager?.canRedo ?? false
        
        print("* REDO", isRedoEnabled)
    }
    
    private func closeUndoGroupChange() {
        isUndoRedoStateInit = false
        isRedoEnabled = undoManager?.canRedo ?? false
        
        print("* CLOSE")
    }
    
    private func restoreUndoManager() {
        self.undoManager?.removeAllActions()
        self.isRedoEnabled = false
        self.isUndoEnabled = false
        self.isUndoRedoStateChanged = false
        self.isUndoRedoStateInit = false
    }
}
