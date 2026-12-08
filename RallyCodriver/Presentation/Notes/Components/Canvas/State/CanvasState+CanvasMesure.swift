// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit

// MARK: - CanvasState Canvas Mesures Extension -
extension CanvasState {
    func updateCanvasHeight(_ canvasHeight: CGFloat) -> CGFloat {
        if canvasPageHeight <= .zero {
            canvasPageHeight = canvasHeight
        }

        return canvasPageHeight
    }

    func lineHeight(for canvasHeight: CGFloat? = nil) -> CGFloat {
        ((canvasHeight ?? canvasPageHeight) / CGFloat(lineConfiguration.lines))
    }

    // Calculate if user did scroll up or down and return calculate new page index
    func calculateNextPage(
        startLocation: CGFloat,
        endLocation: CGFloat
    ) -> Int {
        guard let currentPageId = currentPage else { return 0 }
        let pageIndex = pageIndex(by: currentPageId)

        return switch startLocation > endLocation {
            case true: pageIndex + 1
            case false: pageIndex - 1
        }
    }

    func updateCurrentPage(to nextPageIndex: Int) {
        // Only scroll if offset is greater than 0, it's the first view
        guard nextPageIndex >= 0 else { return }

        // If newOffset is greater than canvas total height. Add new page and
        // do scroll with newOffset
        if nextPageIndex > canvasLastIndex {
            addPage()
        } else {
            delegate?.restoreUndoManager()
        }

        // Calculate what would the current page be and put that page ID on pageGoTo and currentPage
        if let nextCanvasId = canvases[safe: nextPageIndex]?.id {
            let lastIndex = pageIndex(by: currentPage ?? canvases.first?.id ?? .init())
            comeFromPreviousPage = (nextPageIndex > lastIndex)
            updateCanvasPage(nextCanvasId)
            saveCanvasDataOnScroll(lastIndex: lastIndex)
        }
    }

    func updateCurrentPage(to newOffset: CGFloat) {
        // Only scroll if offset is greater than 0, it's the view top
        guard Int(newOffset) >= 0 else {
            // In mode N we can do several lines in scrollRoll type
            updateCanvasPageOffset(0)
            return
        }

        // If newOffset is greater than canvas total height. Add new page and
        // do scroll with newOffset
        if Int(newOffset) >= (Int(canvasPageHeight) * canvasLastIndex) {
            addPage()
        } else {
            delegate?.restoreUndoManager()
        }

        // Calculate what would the current page be and put that page ID on currentPage
        let nextPageIndex = Int(round(newOffset / canvasPageHeight))
        if let nextCanvasId = canvases[safe: nextPageIndex]?.id {
            let lastIndex = pageIndex(by: currentPage ?? canvases.first?.id ?? .init())
            updateCanvasPage(nextCanvasId)
            saveCanvasDataOnScroll(lastIndex: lastIndex)
        }

        updateCanvasPageOffset(newOffset)
    }

    func updateCanvasPageOffset(_ offset: CGFloat) {
        switch offset {
            case _ where offset <= .zero:
                pageCurrentOffset = .zero

            default:
                pageCurrentOffset = offset
        }
    }

    func updateCanvasPageOffset(_ page: UUID?) {
        guard let page else { return }

        if pageCurrentOffset <= .zero {
            updateCanvasPageOffset(pageOffset(for: page))
        }
    }

    /// Calculate the offset needed from zero to advance to the page selected and advance to it.
    /// - Parameters:
    ///   - pageId: UUID of the page to go to.
    func pageOffset(for pageId: UUID) -> CGFloat {
        ((CGFloat(pageIndex(by: pageId)) * canvasPageHeight))
    }

    func canvasScrollableLinesSize() -> CGFloat {
        lineHeight() * CGFloat(canvasScrollableLines())
    }

    private func canvasScrollableLines() -> Int {
        notesMode == .N || notesMode == .P ? Int(visibleCanvasPageHeight / lineHeight()) : 1
    }

    private func saveCanvasDataOnScroll(lastIndex: Int) {
        let currentNoteData = delegate?.document.noteData
        if canvases[safe: lastIndex]?.canvasRendition.dataRepresentation() != currentNoteData?.canvases[safe: lastIndex]?.data  {
            Task { [weak self] in
                await self?.saveDataAndUpdate()
            }
        }
    }
}
