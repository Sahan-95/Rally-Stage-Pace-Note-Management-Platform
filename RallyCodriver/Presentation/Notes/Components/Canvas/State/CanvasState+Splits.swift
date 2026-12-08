// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit

// MARK: - CanvasState Splits Extension -
extension CanvasState {
    func addSplit(
        pageId: UUID,
        touchPoint: CGPoint
    ) {
        let splitPosition = normalizedSplitOrigin(from: touchPoint, includeMenuHeight: false)
        let splitCenterPoint = CGPoint(x: splitPosition.x + .splitHalfSize,
                                       y: splitPosition.y + .splitHalfSize)

        splits.append(
            .init(
                pageId: pageId,
                number: splitNumber(pageId: pageId,
                                    touchPoint: splitCenterPoint,
                                    includeMenuHeight: false),
                lineNumber: calculateTouchedLine(splitCenterPoint,
                                                 includeMenuHeight: false),
                pageNumber: pageIndex(by: pageId),
                positionX: splitPosition.x,
                positionY: splitPosition.y
            )
        )
        updateSplitsNumber()
    }

    func updateSplit(_ split: SplitTimeConfiguration) -> SplitTimeConfiguration {
        splits.removeAll { $0.id == split.id }
        splits.append(
            split.copy(lastUpdate: .now)
        )
        updateSplitsNumber()
        return split
    }

    func updateSplitsData(from noteData: NoteData) {
        splits = noteData.splits.noteSplits.sortedSplits
        finishSplit = noteData.splits.finishSplit ?? .init(pageId: .init(), number: -1, lineNumber: 0, pageNumber: 0, positionX: .zero)
        updateSplitsNumber()
    }

    func updateSplits(for currentCanvases: [CanvasViewData]) {
        splits = splits.filter { split in
            currentCanvases.contains { $0.id == split.pageId }
        }.sortedSplits
        updateSplitsNumber()
    }

    func removeSplit(id: UUID) {
        splits.removeAll { $0.id == id }
        updateSplitsNumber()
    }
    
    func moveSplit(
        split: SplitTimeConfiguration,
        pageId: UUID,
        touchPoint: CGPoint
    ) {
        let splitPosition = clampedSplitOrigin(from: touchPoint, includeMenuHeight: false)
        let splitCenterPoint = CGPoint(x: splitPosition.x + .splitHalfSize,
                                       y: splitPosition.y + .splitHalfSize)

        splits.removeAll { $0.id == split.id }
        splits.append(
            split.copy(
                pageId: pageId,
                number: splitNumber(pageId: pageId,
                                    touchPoint: splitCenterPoint,
                                    includeMenuHeight: false),
                lineNumber: calculateTouchedLine(splitCenterPoint,
                                                 includeMenuHeight: false),
                pageNumber: pageIndex(by: pageId),
                positionX: splitPosition.x,
                positionY: splitPosition.y,
                lastUpdate: .now
            )
        )
        updateSplitsNumber()
    }

    func splitsByPageId(pageId: UUID) -> [SplitTimeConfiguration] {
        splits.filter { $0.pageId == pageId }
    }

    // MARK: - Private functions
    private func updateSplitsNumber() {
        splits = splits.sortedSplits.enumerated().map { (index, split) in
            split.copy(number: index + 1, pageNumber: pageIndex(by: split.pageId))
        }

        Task { [weak self] in
            await self?.saveDataAndUpdate()
        }
    }

    private func splitNumber(
        pageId: UUID,
        touchPoint: CGPoint,
        includeMenuHeight: Bool
    ) -> Int {
        let sortedSplits = splits.sortedSplits
        guard !sortedSplits.isEmpty else { return 1 }

        let comparePageIndex = pageIndex(by: pageId)
        let compareSplitLine = calculateTouchedLine(touchPoint, includeMenuHeight: includeMenuHeight)

        let splitIndex = sortedSplits.firstIndex { split in
            let splitPageIndex = pageIndex(by: split.pageId)

            if splitPageIndex != comparePageIndex {
                return (splitPageIndex > comparePageIndex) ? true : false
            } else if split.lineNumber != compareSplitLine {
                return (split.lineNumber > compareSplitLine) ? true : false
            } else {
                return (split.positionX > touchPoint.x) ? true : false
            }
        }

        return (splitIndex ?? sortedSplits.count) + 1
    }

    private func calculateTouchedLine(_ touchPoint: CGPoint, includeMenuHeight: Bool) -> Int {
        let menuHeight = includeMenuHeight ? (UIScreen.main.bounds.height - canvasPageHeight) : 0
        let adjustedY = touchPoint.y - menuHeight
        let lineIndex = floor(adjustedY / lineHeight())
        return max(0, min(Int(lineIndex), lineConfiguration.lines - 1))
    }

    private func normalizedSplitOrigin(from touchPoint: CGPoint, includeMenuHeight: Bool) -> CGPoint {
        let menuHeight = includeMenuHeight ? (UIScreen.main.bounds.height - canvasPageHeight) : 0
        let contentTop = includeMenuHeight ? menuHeight : 0
        let minX: CGFloat = 0
        let maxX = max(minX, canvasPageWidth - .splitSize)
        let minY = contentTop
        let maxY = max(minY, contentTop + canvasPageHeight - .splitSize)

        let targetX = touchPoint.x - .splitHalfSize
        let targetY = touchPoint.y - .splitHalfSize

        return CGPoint(
            x: min(max(targetX, minX), maxX),
            y: min(max(targetY, minY), maxY)
        )
    }

    private func clampedSplitOrigin(from origin: CGPoint, includeMenuHeight: Bool) -> CGPoint {
        let menuHeight = includeMenuHeight ? (UIScreen.main.bounds.height - canvasPageHeight) : 0
        let contentTop = includeMenuHeight ? menuHeight : 0
        let minX: CGFloat = 0
        let maxX = max(minX, canvasPageWidth - .splitSize)
        let minY = contentTop
        let maxY = max(minY, contentTop + canvasPageHeight - .splitSize)

        return CGPoint(
            x: min(max(origin.x, minX), maxX),
            y: min(max(origin.y, minY), maxY)
        )
    }
}

private extension CGFloat {
    static let splitSize: CGFloat = 90
    static let splitHalfSize: CGFloat = splitSize / 2
}
