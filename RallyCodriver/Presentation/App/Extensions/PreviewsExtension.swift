// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

enum PreviewDeviceName: String, CaseIterable {
    case iPadAir10_9 = "iPad Air (5th generation)"
    case iPadPro12_9 = "iPad Pro (12.9-inch) (6th generation)"
    case iPadMini = "iPad mini (6th generation)"

    static var all: [String] {
        PreviewDeviceName.allCases.map { $0.rawValue }
    }
}

extension PreviewProvider {
    // MARK: - DOCUMENT -
    static var document: DocumentData {
        .init(
            stageData: stageData,
            settingsData: settingsData
        )
    }

    static var stageData: StageData {
        .init(
            year: "2023",
            championship: "WRC",
            rally: "MONTECARLO",
            coverData: stageCover,
            stageInfo: stageInfo
        )
    }

    static var stageCover: CoverData {
        .init(type: .specialStage,
              stageRuns: stageRuns)
    }

    static var stageInfo: StageInfoData {
        .init(
            description: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Cras imperdiet elit odio, a congue ante dictum quis. Duis suscipit sapien non neque finibus condimentum vel nec nibh. Morbi pellentesque, dolor quis commodo vehicula, justo leo iaculis nulla, vel tempus tortor elit vitae dolor. Nulla sed elit gravida massa sagittis dictum et tincidunt leo. Phasellus mi turpis, auctor porttitor purus quis, laoreet efficitur tellus. Quisque et elit leo. In et pellentesque purus, nec gravida dolor. Aenean lacus lacus, condimentum id justo eget, sodales tincidunt odio. Maecenas sit amet leo luctus, luctus lorem eu, tempor lacus. In sed ullamcorper enim, quis vulputate ligula. Donec a faucibus nunc, in egestas magna.\nMaecenas condimentum suscipit auctor. Praesent vestibulum vestibulum ipsum non porttitor. Phasellus erat ex, iaculis eget enim ac, hendrerit rhoncus nisl. Nam tincidunt lectus at turpis malesuada, eget eleifend nibh hendrerit. Morbi efficitur massa eget nisl dignissim bibendum. Quisque at est id justo pellentesque maximus. Donec diam nunc, finibus et augue id, viverra lacinia nunc. Integer pharetra ipsum non pellentesque tincidunt. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per inceptos himenaeos.",
            ratings: [
                .init(key: "nivel de grip", value: "3/5"),
                .init(key: "nivel de grava", value: "-"),
                .init(key: "bacheado", value: "3/5"),
                .init(key: "ancho pista", value: "6m"),
                .init(key: "velocidad media", value: "100km/h"),
                .init(key: "posibilidad de cuts", value: "1/5"),
                .init(key: "riesgo pinchazos", value: "1/5"),
                .init(key: "suciedad", value: "10%"),
                .init(key: "", value: ""),
                .init(key: "", value: ""),
                .init(key: "", value: ""),
                .init(key: "", value: ""),
                .init(key: "", value: "")
            ],
            tyresElections: [
                .init(election: 1,
                      avLeft: "HARD",
                      avRight: "HARD",
                      arLeft: "HARD",
                      arRight: "HARD",
                      spareLeft: "HARD",
                      spareRight: "HARD"),
                .init(election: 2,
                      avLeft: "HARD",
                      avRight: "HARD",
                      arLeft: "SOFT",
                      arRight: "SOFT",
                      spareLeft: "SOFT",
                      spareRight: "HARD")
            ],
            tyresPressuresAndTemperatures : [
                .init(election: 1,
                      avLeft: "HARD",
                      avRight: "HARD",
                      arLeft: "HARD",
                      arRight: "HARD")
            ],
            audioFiles: []
        )
    }

    static var stageRun: StageRunData {
        .init(
            id: UUID(),
            num: "SSS10",
            time: .init(hours: 19, minutes: 05, seconds: 00),
            name: "La Bollène-Vésubie",
            needLights: false,
            distance: 115.120
        )
    }

    static var stageRuns: [StageRunData] {
        [
            .init(
                id: UUID(),
                num: "SSS10",
                time: .init(hours: 12, minutes: 00, seconds: 00),
                name: "La Bollène-Vésubie",
                needLights: false,
                distance: 1.120
            ),
            .init(
                id: UUID(),
                num: "1",
                time: .init(hours: 09, minutes: 30, seconds: 00),
                name: "La Bollène-Vésubie",
                needLights: false,
                distance: 11.120
            ),
            .init(
                id: UUID(),
                num: "2",
                time: .init(hours: 22, minutes: 15, seconds: 00),
                name: "La Bollène-Vésubie",
                needLights: true,
                distance: 115.120
            )
        ]
    }

    static var stageRunViewData: StageRunViewData {
        .init(
            id: UUID(),
            num: "1",
            time: "",
            name: "",
            needLights: false,
            distance: "",
            isSelected: false
        )
    }

    // MARK: - FOLDERS -
    static var folderTrash: TrashArchive {
        .init(
            originalUrl: URL(string: "File/Documents/2023/ERC/Montecarlo/Roadbook")!,
            trashUrl: URL(string: "File/Documents/2023/ERC/Montecarlo/Roadbook")!,
            dateDeleted: "2023-09-13 10:13:05",
            type: .folder
        )
    }

    static var fileTrash: TrashArchive {
        .init(
            originalUrl: URL(string: "File/Documents/2023/ERC/Montecarlo/Roadbook")!,
            trashUrl: URL(string: "File/Documents/2023/ERC/Montecarlo/Roadbook")!,
            dateDeleted: "2023-09-13 10:13:05",
            type: .file,
            fileType: .pdf
        )
    }

    static var folders: [any ArchiveProtocol] {
        [
            FolderData(creationDate: Date(),
                       modificationDate: Date(),
                       name: "Roadbook",
                       url: .init(filePath: "2023/ERC/Montecarlo/Roadbook"),
                       type: .folder),
            FolderData(creationDate: Date(),
                       modificationDate: Date(),
                       name: "Pacenotes",
                       url: .init(filePath: "2023/ERC/Montecarlo/Pacenotes"),
                       type: .folder),
            FolderData(creationDate: Date(),
                       modificationDate: Date(),
                       name: "Notice board",
                       url: .init(filePath: "2023/ERC/Montecarlo/Notice board"),
                       type: .folder),
            FileData(creationDate: Date(),
                     modificationDate: Date(),
                     name: "SSS1",
                     url: .init(filePath: "2023/ERC/Montecarlo/Pacenotes/Special Stage"),
                     type: .file,
                     fileType: .rc),
            FileData(creationDate: Date(),
                     modificationDate: Date(),
                     name: "SSS1 PDF",
                     url: .init(filePath: "2023/ERC/Montecarlo/Pacenotes/Special Stage"),
                     type: .file,
                     fileType: .pdf),
            FileData(creationDate: Date(),
                     modificationDate: Date(),
                     name: "SSS1 MP3",
                     url: .init(filePath: "2023/ERC/Montecarlo/Pacenotes/Special Stage"),
                     type: .file,
                     fileType: .mp3),
            FileData(creationDate: Date(),
                     modificationDate: Date(),
                     name: "SSS1 VIDEO",
                     url: .init(filePath: "2023/ERC/Montecarlo/Pacenotes/Special Stage"),
                     type: .file,
                     fileType: .avi)
        ]
    }
    
    // MARK: - FILE -
    static var file: any ArchiveProtocol {
        FileData(creationDate: Date(),
                 modificationDate: Date(),
                 name: "SSS1 VIDEO",
                 url: .init(filePath: "2023/ERC/Montecarlo/Pacenotes/Special Stage"),
                 type: .file,
                 fileType: .avi)
    }

    // MARK: - SETTINGS -
    static var settingsData: SettingsData {
        .init(
            id: UUID(),
            name: Constants.settingsDefaultName,
            pageLines: 5,
            modeN: .init(
                orientation: .landscape,
                scrollType: .fullPage,
                pageNumberAlignment: .bottomLeading,
                pageCounterType: .backward,
                toolEraserType: .pixel,
                pageSettings: .init(),
                toolsSettings: tools,
                magicButtonsSettings: []
            ),
            modeR: .init(
                orientation: .landscape,
                scrollType: .fullPage,
                pageNumberAlignment: .bottomLeading,
                pageCounterType: .backward,
                toolEraserType: .pixel,
                pageSettings: .init(),
                toolsSettings: tools,
                magicButtonsSettings: []
            ),
            modeP: .init(
                orientation: .portrait,
                scrollType: .fullPage,
                pageNumberAlignment: .bottomTrailing,
                pageCounterType: .foward,
                toolEraserType: .vector,
                pageSettings: .init(),
                toolsSettings: tools,
                magicButtonsSettings: []
            ),
            distanceUnitType: .km
        )
    }
    
    static var tool: CanvasTool {
        .init(type: .inkingTool,
              tool: PKInkingTool(.pen,
                                 color: Color.grayDarkest.uiColor(),
                                 width: Constants.pencilMinSize),
              values: [Color.grayDarkest, Color.green, Color.yellow, Color.red],
              sizes: Constants.pencilSizes)
    }

    static var tools: [any ToolbarItem] {
        [
            CanvasTool(type: .inkingTool,
                       tool: PKInkingTool(.pen,
                                          color: Color.grayDarkest.uiColor(),
                                          width: Constants.pencilMinSize),
                       values: [Color.grayDarkest, Color.green, Color.yellow, Color.red],
                       sizes: Constants.pencilSizes),
            CanvasTool(type: .inkingTool,
                       tool: PKInkingTool(.marker,
                                          color: .green,
                                          width: Constants.markerMinSize),
                       values: [Color.green, Color.black, Color.yellow, Color.red],
                       sizes: Constants.markerSizes),
            CanvasTool(type: .inkingCorrectorTool,
                       tool: PKInkingTool(.pen,
                                          color: .yellow,
                                          width: Constants.correctorMinSize),
                       values: [Color.yellow, Color.white, Color.black],
                       sizes: Constants.correctorSizes),
            CanvasTool(type: .eraserTool,
                       tool: PKEraserTool(.fixedWidthBitmap,
                                          width: Constants.eraserMinSize),
                       values: Constants.eraserSizes,
                       sizes: Constants.eraserSizes),
            CanvasTool(type: .lineWidthTool,
                       values: []),
            CanvasTool(type: .lassoTool,
                       tool: PKLassoTool(),
                       values: []),
            ToolbarAction(type: .undo),
            ToolbarAction(type: .redo),
            ToolbarAction(type: .managePages)
        ]
    }

    static var stageInfoRatings: [RatingViewData] {
        [
            .init(key: "nivel de grip", value: "3/5", isDefault: true),
            .init(key: "nivel de grava", value: "-", isDefault: true),
            .init(key: "bacheado", value: "3/5", isDefault: true),
            .init(key: "ancho pista", value: "6m", isDefault: true),
            .init(key: "velocidad media", value: "100km/h", isDefault: true),
            .init(key: "posibilidad de cuts", value: "1/5", isDefault: true),
            .init(key: "riesgo pinchazos", value: "1/5", isDefault: true),
            .init(key: "suciedad", value: "10%", isDefault: true),
            .init(key: "", value: ""),
            .init(key: "", value: ""),
            .init(key: "", value: ""),
            .init(key: "", value: ""),
            .init(key: "", value: "")
        ]
    }

    static var stageInfoTyresElections: [TyresElectionViewData] {
        [
            .init(election: 1,
                  avLeft: "",
                  avRight: "",
                  arLeft: "",
                  arRight: "",
                  spareLeft: "",
                  spareRight: ""),
            .init(election: 2,
                  avLeft: "",
                  avRight: "",
                  arLeft: "",
                  arRight: "",
                  spareLeft: "",
                  spareRight: "")
        ]
    }
    
    static var stageInfoTyresPressuresAndTemperatures: TyresPressureAndTemperatureViewData {
        .init(election: 1,
              avLeft: "",
              avRight: "",
              arLeft: "",
              arRight: "")
    }

    // MARK: - STATES -
    static var documentState: DocumentState {
        .init(
            document: document
        )
    }

    static var suscriptionState: SubscriptionsState {
        .init()
    }

    static var coverState: CoverState {
        .init(
            stageData: stageData,
            splitsData: nil,
            distanceUnit: .km
        )
    }

    static var settingsState: SettingsState {
        .init(
            settingsType: .fromGlobal,
            document: document,
            settingsTemplate: nil
        )
    }

    static var stageInfoState: StageInfoState {
        .init(stageInfo: stageInfo)
    }

    static var notesState: NotesState {
        NotesState(document: document,
                   stageRunSelected: stageRun,
                   splitsToCompare: nil)
    }

    static var canvasState: CanvasState {
        CanvasState(viewSafeAreaSize: .init(top: 0, leading: 0, bottom: 44, trailing: 0))
    }
}
