// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct NoteSettings: Codable {
    var orientation: SimpleOrientation
    var scrollType: CanvasScrollType
    var pageNumberAlignment: PageCounterAlignment
    var pageCounterType: PageCounterType
    var toolEraserType: ToolEraserType
    var pageSettings: PageSettings
    var toolsSettings: [any ToolbarItem]
    var magicButtonsSettings: [CanvasTool?]
    var isActiveMagicButtons: Bool

    enum CodingKeys: CodingKey {
        case orientation
        case scrollType
        case pageNumberAlignment
        case pageCounterType
        case toolEraserType
        case pageSettings
        case toolsSettings
        case magicButtonsSettings
        case isActiveMagicButtons
    }

    init(orientation: SimpleOrientation,
         scrollType: CanvasScrollType,
         pageNumberAlignment: PageCounterAlignment,
         pageCounterType: PageCounterType,
         toolEraserType: ToolEraserType,
         pageSettings: PageSettings,
         toolsSettings: [any ToolbarItem],
         magicButtonsSettings: [CanvasTool?],
         isActiveMagicButtons: Bool = false) {

        self.orientation = orientation
        self.scrollType = scrollType
        self.pageNumberAlignment = pageNumberAlignment
        self.pageCounterType = pageCounterType
        self.toolEraserType = toolEraserType
        self.pageSettings = pageSettings
        self.toolsSettings = toolsSettings
        self.magicButtonsSettings = magicButtonsSettings
        self.isActiveMagicButtons = isActiveMagicButtons
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        orientation = try container.decode(SimpleOrientation.self, forKey: .orientation)
        scrollType = try container.decode(CanvasScrollType.self, forKey: .scrollType)
        pageNumberAlignment = try container.decode(PageCounterAlignment.self, forKey: .pageNumberAlignment)
        pageCounterType = try container.decode(PageCounterType.self, forKey: .pageCounterType)
        toolEraserType = try container.decode(ToolEraserType.self, forKey: .toolEraserType)
        pageSettings = try container.decode(PageSettings.self, forKey: .pageSettings)
        magicButtonsSettings = try container.decode([CanvasTool?].self, forKey: .magicButtonsSettings)

        var toolsSettingsContainer = try container.nestedUnkeyedContainer(forKey: .toolsSettings)
        var decodedToolsSettings: [any ToolbarItem] = []
        while !toolsSettingsContainer.isAtEnd {
            if let canvasToolSetting = try? toolsSettingsContainer.decode(CanvasTool.self) {
                decodedToolsSettings.append(canvasToolSetting)
            } else if let toolbarActionSetting = try? toolsSettingsContainer.decode(ToolbarAction.self) {
                decodedToolsSettings.append(toolbarActionSetting)
            }
        }

        toolsSettings = decodedToolsSettings
        isActiveMagicButtons = try container.decodeIfPresent(Bool.self, forKey: .isActiveMagicButtons) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.orientation, forKey: .orientation)
        try container.encode(self.scrollType, forKey: .scrollType)
        try container.encode(self.pageNumberAlignment, forKey: .pageNumberAlignment)
        try container.encode(self.pageCounterType, forKey: .pageCounterType)
        try container.encode(self.toolEraserType, forKey: .toolEraserType)
        try container.encode(self.pageSettings, forKey: .pageSettings)
        try container.encode(self.magicButtonsSettings, forKey: .magicButtonsSettings)

        var toolsSettingsContainer = container.nestedUnkeyedContainer(forKey: .toolsSettings)
        for toolSetting in self.toolsSettings {
            try toolsSettingsContainer.encode(toolSetting)
        }
        try container.encode(self.isActiveMagicButtons, forKey: .isActiveMagicButtons)
    }
}
