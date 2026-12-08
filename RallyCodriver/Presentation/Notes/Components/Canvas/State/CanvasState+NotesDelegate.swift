// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit

// MARK: - CanvasState NotesStateDelegate Extension -
extension CanvasState: NotesStateDelegate {
    func update(notesMode: NoteModeType) {
        currentMagicTool = nil
        restoreSplitActions()
        delegate?.restoreUndoManager()
        updatePageConfiguration(notesMode: notesMode)
    }

    func update(split: SplitTimeConfiguration) -> SplitTimeConfiguration {
        updateSplit(split)
    }

    func updateDocumentSettings() {
        updatePageConfiguration(notesMode: notesMode)
    }

    func addSplitTime(_ splitTime: SplitTime?, to split: SplitTimeConfiguration) {
        guard let splitTime else { return }
        splits.removeAll { $0.id == split.id }

        var splitUpdated = split
        splitUpdated.times.append(splitTime)

        splits.append(
            splitUpdated.copy(lastUpdate: .now)
        )

        splits = splits.sortedSplits
    }

    func addFinishSplitTime(_ splitTime: SplitTime?) {
        guard let splitTime else { return }
        
        if finishSplit == nil {
            finishSplit = .init(pageId: .init(), number: -1, lineNumber: -1, pageNumber: 0, positionX: .zero)
        }
        
        finishSplit?.times.append(splitTime)
        finishSplit?.lastUpdate = .now
    }

    func noteDataUpdated() -> NoteData {
        getUpdatedNoteData()
    }

    func clearDelegate() {
        delegate = nil
        canvases.removeAll()
    }

    func restoreSplitActions() {
        isAddSplitTapped = false
        currentMagicTool = nil
    }

    func activateSplitTimeMode() {
        let splitTimeTool = CanvasTool(id: "toolbar_split_time", type: .splitTime)
        updateMagicButtonTool(splitTimeTool)
    }

    var isSplitTimeModeActive: Bool {
        isAddSplitTapped
    }
}
