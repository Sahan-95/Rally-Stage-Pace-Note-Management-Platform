// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import PencilKit
import SwiftUI

protocol GetNotebookSettingsUseCaseProtocol {
    var originalSettings: SettingsData { get }
    var originalPageCounterAlignments: [SettingsOptionDropdownView<PageCounterAlignment>.Option] { get }
    var originalAvailablesLinesNumber: [SettingsOptionDropdownView<Int>.Option] { get }
    var originalReadingLinePosition: [SettingsOptionDropdownView<Int>.Option] { get }

}

final class GetNotebookSettingsUseCase: GetNotebookSettingsUseCaseProtocol {
    @Injected private var settingsRepository: SettingsRepositoryProtocol

    var originalSettings: SettingsData {
        SettingsData(
            id: UUID(),
            creationDate: .now,
            modificationDate: .now,
            version: Versions.settings,
            name: Constants.settingsDefaultName,
            pageLines: Constants.settingsDefaultLines,
            modeN: .init(
                orientation: .portrait,
                scrollType: .fullPage,
                pageNumberAlignment: .bottomTrailing,
                pageCounterType: .foward,
                toolEraserType: .vector,
                pageSettings: .init(),
                toolsSettings: defaultToolsSettingsModeN,
                magicButtonsSettings: defaultMagicButtonsSettingsModeN,
                isActiveMagicButtons: true
            ),
            modeR: .init(
                orientation: .portrait,
                scrollType: .fullPage,
                pageNumberAlignment: .bottomTrailing,
                pageCounterType: .foward,
                toolEraserType: .vector,
                pageSettings: .init(isReadingLineActive: false,
                                    readingLine: -1),
                toolsSettings: defaultToolsSettingsModeR,
                magicButtonsSettings: defaultMagicButtonsSettingsModeR,
                isActiveMagicButtons: true
            ),
            modeP: .init(
                orientation: .portrait,
                scrollType: .fullPage,
                pageNumberAlignment: .bottomTrailing,
                pageCounterType: .foward,
                toolEraserType: .vector,
                pageSettings: .init(),
                toolsSettings: defaultToolsSettingsModeP,
                magicButtonsSettings: defaultMagicButtonsSettingsModeP,
                isActiveMagicButtons: true
            ),
            filename: Constants.settingsDefaultFilename,
            distanceUnitType: .km
        )
    }

    var originalPageCounterAlignments: [SettingsOptionDropdownView<PageCounterAlignment>.Option] = [
        .init(title: Alignment.bottomTrailing.description,
              data: PageCounterAlignment.bottomTrailing),
        .init(title: Alignment.bottomLeading.description,
              data: PageCounterAlignment.bottomLeading),
        .init(title: Alignment.topTrailing.description,
              data: PageCounterAlignment.topTrailing),
        .init(title: Alignment.topLeading.description,
              data: PageCounterAlignment.topLeading)
    ]

    var originalAvailablesLinesNumber: [SettingsOptionDropdownView<Int>.Option] = [
        .init(title: "4",
              data: 4),
        .init(title: "5",
              data: 5),
        .init(title: "6",
              data: 6),
        .init(title: "7",
              data: 7),
        .init(title: "8",
              data: 8)
    ]

    var originalReadingLinePosition: [SettingsOptionDropdownView<Int>.Option] = [
        .init(title: "4",
              data: 4),
        .init(title: "5",
              data: 5),
        .init(title: "6",
              data: 6),
        .init(title: "7",
              data: 7),
        .init(title: "8",
              data: 8)
    ]

    private let defaultToolsSettingsModeN: [any ToolbarItem] =
    [
        CanvasTool(id: "1",
                   type: .inkingTool,
                   tool: PKInkingTool(.pen,
                                      color: Color.black.uiColor(),
                                      width: Constants.pencilMinSize),
                   values: [Color.black, Color.red, Color.blue, Color.green],
                   sizes: Constants.pencilSizes,
                   indexSizeSelectedValue: Constants.pencilMinSizeIndex,
                   isSelectable: true,
                   isActive: true),
        CanvasTool(id: "2",
                   type: .inkingTool,
                   tool: PKInkingTool(.marker,
                                      color: .red,
                                      width: Constants.markerMinSize),
                   values: [Color.red, Color.blue, Color.green, Color.yellow],
                   sizes: Constants.markerSizes,
                   indexSizeSelectedValue: Constants.markerMinSizeIndex,
                   isSelectable: true),
//        CanvasTool(id: "3",
//                   type: .inkingCorrectorTool,
//                   tool: PKInkingTool(.pen,
//                                      color: Color.toolCorrectorGray.uiColor(),
//                                      width: Constants.correctorMinSize),
//                   values: [Color.toolCorrectorGray, Color.toolCorrectorWhite, Color.toolCorrectorSepia],
//                   sizes: Constants.correctorSizes,
//                   indexSizeSelectedValue: Constants.correctorMinSizeIndex,
//                   isSelectable: true),
        CanvasTool(id: "3",
                   type: .changeColorTool,
                   values: [],
                   isSelectable: true),
        CanvasTool(id: "4",
                   type: .eraserDropdownTool,
                   values: [],
                   isSelectable: true),
//        CanvasTool(id: "5",
//                   type: .lineWidthTool,
//                   values: Constants.lineWidthPickerSizes,
//                   indexSizeSelectedValue: Constants.pencilMinSizeIndex),
        CanvasTool(id: "5",
                   type: .lassoTool,
                   tool: PKLassoTool(),
                   values: [],
                   isSelectable: true),
        CanvasTool(id: "6",
                   type: .iconoDropdownTool,
                   values: [],
                   isSelectable: true),
    ]

    private let defaultToolsSettingsModeP: [any ToolbarItem] =
    [
        CanvasTool(id: "1",
                   type: .inkingTool,
                   tool: PKInkingTool(.pen,
                                      color: Color.black.uiColor(),
                                      width: Constants.pencilMinSize),
                   values: [Color.black, Color.red, Color.blue, Color.green],
                   sizes: Constants.pencilSizes,
                   indexSizeSelectedValue: Constants.pencilMinSizeIndex,
                   isSelectable: true,
                   isActive: true),
        CanvasTool(id: "2",
                   type: .inkingTool,
                   tool: PKInkingTool(.marker,
                                      color: .red,
                                      width: Constants.markerMinSize),
                   values: [Color.red, Color.blue, Color.green, Color.yellow],
                   sizes: Constants.markerSizes,
                   indexSizeSelectedValue: Constants.markerMinSizeIndex,
                   isSelectable: true),
//        CanvasTool(id: "3",
//                   type: .inkingCorrectorTool,
//                   tool: PKInkingTool(.pen,
//                                      color: Color.toolCorrectorGray.uiColor(),
//                                      width: Constants.correctorMinSize),
//                   values: [Color.toolCorrectorGray, Color.toolCorrectorWhite, Color.toolCorrectorSepia],
//                   sizes: Constants.correctorSizes,
//                   indexSizeSelectedValue: Constants.correctorMinSizeIndex,
//                   isSelectable: true),
        CanvasTool(id: "3",
                   type: .changeColorTool,
                   values: [],
                   isSelectable: true),
        CanvasTool(id: "4",
                   type: .eraserDropdownTool,
                   values: [],
                   isSelectable: true),
//        CanvasTool(id: "5",
//                   type: .lineWidthTool,
//                   values: Constants.lineWidthPickerSizes,
//                   indexSizeSelectedValue: Constants.pencilMinSizeIndex),
        CanvasTool(id: "5",
                   type: .lassoTool,
                   tool: PKLassoTool(),
                   values: [],
                   isSelectable: true),
        CanvasTool(id: "6",
                   type: .iconoDropdownTool,
                   values: [],
                   isSelectable: true),
    ]
    
    private let defaultToolsSettingsModeR: [any ToolbarItem] =
    [
        CanvasTool(id: "1",
                   type: .inkingTool,
                   tool: PKInkingTool(.pen,
                                      color: Color.blue.uiColor(),
                                      width: Constants.pencilMinSize),
                   values: [Color.black, Color.red, Color.blue, Color.green],
                   sizes: Constants.pencilSizes,
                   indexSizeSelectedValue: Constants.pencilMinSizeIndex,
                   isSelectable: true,
                   isActive: true),
        CanvasTool(id: "2",
                   type: .inkingTool,
                   tool: PKInkingTool(.marker,
                                      color: .red,
                                      width: Constants.markerMinSize),
                   values: [Color.red, Color.blue, Color.green, Color.yellow],
                   sizes: Constants.markerSizes,
                   indexSizeSelectedValue: Constants.markerMinSizeIndex,
                   isSelectable: true),
        CanvasTool(id: "3",
                   type: .eraserDropdownTool,
                   values: [],
                   isSelectable: true),
    ]

    private let defaultMagicButtonsSettingsModeN: [CanvasTool] =
    [
        CanvasTool(id: "603",
                   type: .splitTime,
                   values: []),
        CanvasTool(id: "601",
                   type: .inkingTool,
                   tool: PKInkingTool(.marker,
                                      color: .yellow,
                                      width: Constants.markerMinSize),
                   values: []),
        CanvasTool(id: "602",
                   type: .inkingTool,
                   tool: PKInkingTool(.pen,
                                      color: .red,
                                      width: Constants.pencilMinSize),
                   values: []),
        CanvasTool(id: "600",
                   type: .vectorEraserTool,
                   tool: PKEraserTool(.vector),
                   values: [],
                   isSelectable: true)
    ]
    
    private let defaultMagicButtonsSettingsModeP: [CanvasTool] =
    [
        CanvasTool(id: "603",
                   type: .splitTime,
                   values: []),
        CanvasTool(id: "601",
                   type: .inkingTool,
                   tool: PKInkingTool(.marker,
                                      color: .yellow,
                                      width: Constants.markerMinSize),
                   values: []),
        CanvasTool(id: "602",
                   type: .inkingTool,
                   tool: PKInkingTool(.pen,
                                      color: .red,
                                      width: Constants.pencilMinSize),
                   values: []),
        CanvasTool(id: "600",
                   type: .vectorEraserTool,
                   tool: PKEraserTool(.vector),
                   values: [],
                   isSelectable: true)
    ]

    private let defaultMagicButtonsSettingsModeR: [CanvasTool] =
    [
        CanvasTool(id: "601",
                   type: .inkingTool,
                   tool: PKInkingTool(.marker,
                                      color: .red,
                                      width: Constants.markerMinSize),
                   values: []),
        CanvasTool(id: "602",
                   type: .inkingTool,
                   tool: PKInkingTool(.pen,
                                      color: Color.black.uiColor(),
                                      width: Constants.pencilMinSize),
                   values: []),
        CanvasTool(id: "600",
                   type: .vectorEraserTool,
                   tool: PKEraserTool(.vector),
                   values: [],
                   isSelectable: true)
    ]
}
