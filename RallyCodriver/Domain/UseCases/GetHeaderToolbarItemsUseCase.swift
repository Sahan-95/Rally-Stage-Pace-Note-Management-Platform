// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol GetHeaderToolbarItemsUseCaseProtocol {
    func headerToolbarItems(for mode: NoteModeType) -> [ToolbarAction]
    func headerCanvasToolbarActionItems(for mode: NoteModeType) -> [ToolbarAction]
}

final class GetHeaderToolbarItemsUseCase: GetHeaderToolbarItemsUseCaseProtocol {
    private var headerNToolbarItems: [ToolbarAction] = [
       ToolbarAction(id: "100", type: .gps, isSelectable: true),
       ToolbarAction(id: "101", type: .magicButtons, isSelectable: true),
       ToolbarAction(id: "102", type: .timeSplit, isSelectable: true),
       ToolbarAction(id: "104", type: .settings)
    ]

    private var headerRToolbarItems: [ToolbarAction] = [
        ToolbarAction(id: "103", type: .toolsSelector, isSelectable: true),
        ToolbarAction(id: "101", type: .magicButtons, isSelectable: true),
        ToolbarAction(id: "100", type: .gps, isSelectable: true)
    ]

    private var headerNCanvasToolbarActionItems: [ToolbarAction] = [
       ToolbarAction(id: "200", type: .undo),
       ToolbarAction(id: "201", type: .redo),
       ToolbarAction(id: "202", type: .managePages)
    ]

    private var headerRCanvasToolbarActionItems: [ToolbarAction] = [
        ToolbarAction(id: "200", type: .undo),
        ToolbarAction(id: "201", type: .redo)
    ]

    func headerToolbarItems(for mode: NoteModeType) -> [ToolbarAction] {
        switch mode {
            case .N: return headerNToolbarItems
            case .R: return headerRToolbarItems
            case .P: return headerNToolbarItems
        }
    }

    func headerCanvasToolbarActionItems(for mode: NoteModeType) -> [ToolbarAction] {
        switch mode {
            case .N: return headerNCanvasToolbarActionItems
            case .R: return headerRCanvasToolbarActionItems
            case .P: return headerNCanvasToolbarActionItems
        }
    }
}
