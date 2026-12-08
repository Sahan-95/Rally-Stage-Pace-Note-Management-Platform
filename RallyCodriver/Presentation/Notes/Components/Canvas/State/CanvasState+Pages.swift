// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit

// MARK: - CanvasState Canvas Functions Extension -
extension CanvasState {
    func addPage() {
        addPage(at: canvasLastIndex + 1)
    }

    func addPage(at position: Int) {
        guard !isAddingPage else { return }
        isAddingPage = true
        delegate?.dispatchShowAddAnimation()

        if canvases.isEmpty {
            canvases.append(getNewPage())
        } else {
            canvases.insert(getNewPage(),
                            at: position)
        }

        delegate?.restoreUndoManager()

        Task { [weak self] in
            await self?.saveDataAndUpdate()
            self?.isAddingPage = false
        }
    }

    func deletePage(at: Int) {
        canvases.remove(at: at)
    }

    func getNewPage() -> CanvasViewData {
        .init(
            id: UUID(),
            canvasRendition: PKDrawing(),
            canvasImage: Data(),
            splitActions: .init(
                removeSplit: self.removeSplit(id:),
                addSplit: self.addSplit(pageId:touchPoint:),
                moveSplit: self.moveSplit(split:pageId:touchPoint:),
                isAddSplitTapped: { self.isAddSplitTapped }
            )
        )
    }

    func isFirstPage(by id: UUID) -> Bool {
        canvases.first?.id == id
    }

    func isLastPage(by id: UUID) -> Bool {
        canvases.last?.id == id
    }

    func pageIndex(by id: UUID) -> Int {
        canvases.firstIndex { $0.id == id } ?? 0 // aquí
    }

    func updateCanvasPage(_ page: UUID?, and offset: CGFloat? = nil) {
        currentPage = page
        pageGoTo = currentPage
    }
}
