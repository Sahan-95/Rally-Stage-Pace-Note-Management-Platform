// Copyright ©2023 Rally Solutions. All rights reserved.

import PencilKit
import SwiftUI

// MARK: - CanvasTool Type -
enum CanvasToolType: Codable {
    case inkingTool
    case inkingCorrectorTool
    case eraserTool
    case vectorEraserTool
    case lassoTool
    case lineWidthTool
    case splitTime
    case colorTool
    case changeColorTool
    case iconoDropdownTool
    case eraserDropdownTool

}

// MARK: - CanvasTool -
struct CanvasTool: ToolbarItem, Codable {
    var id = UUID().uuidString
    var type: CanvasToolType
    var tool: PKTool?
    var values: [AnyHashable] = []
    var indexSelectedValue: Int = 0
    var sizes: [CGFloat] = []
    var indexSizeSelectedValue: Int = 0
    var isSelectable = false {
        didSet {
            if !isSelectable {
                isActive = false
            }
        }
    }
    private(set) var isActive = false

    enum CodingKeys: CodingKey {
        case id, type, tool, values, indexSelectedValue, sizes, indexSizeSelectedValue, isSelectable, isActive
    }

    init(id: String = UUID().uuidString, type: CanvasToolType, tool: PKTool? = nil, indexSelectedValue: Int = 0, values: [AnyHashable] = [], sizes: [CGFloat] = [], indexSizeSelectedValue: Int = 0, isSelectable: Bool = false, isActive: Bool = false) {
        self.id = id
        self.type = type
        self.tool = tool
        self.values = values
        self.indexSelectedValue = indexSelectedValue
        if (type == .inkingCorrectorTool) { self.sizes = Constants.correctorSizes } else { self.sizes = sizes }
        self.indexSizeSelectedValue = indexSizeSelectedValue
        self.isSelectable = isSelectable
        self.isActive = isActive
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)
        type = try container.decode(CanvasToolType.self, forKey: .type)

        if let codableTool = try? container.decodeIfPresent(CodablePKTool.self, forKey: .tool) {
            tool = codableTool.toTool
        } else {
            tool = nil
        }

        values = (try container.decode([AnyCodable].self, forKey: .values)).map { $0.value as AnyHashable }
        sizes = try container.decode([CGFloat].self, forKey: .sizes)
        indexSizeSelectedValue = try container.decode(Int.self, forKey: .indexSizeSelectedValue)
        isSelectable = try container.decode(Bool.self, forKey: .isSelectable)
        isActive = try container.decode(Bool.self, forKey: .isActive)
        
        if (type == .inkingCorrectorTool) { sizes = Constants.correctorSizes }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try container.encode(type, forKey: .type)
        if let tool {
            let codableTool = CodablePKTool(tool,
                                            toolType: type)
            try container.encode(codableTool, forKey: .tool)
        }

        try container.encode(values.map { AnyCodable($0) }, forKey: .values)
        try container.encode(sizes, forKey: .sizes)
        try container.encode(indexSizeSelectedValue, forKey: .indexSizeSelectedValue)
        try container.encode(isSelectable, forKey: .isSelectable)
        try container.encode(isActive, forKey: .isActive)
    }

    // MARK: - Properties -
    var icon: Image? {
        switch type {
            case .inkingTool:
                switch tool {
                    case let inkTool as PKInkingTool: return inkTool.inkType == .marker ? .iconNotesMarker : .iconNotesPencil
                    default: return .iconNotesPencil
                }

            case .inkingCorrectorTool: return .iconNotesCorrector
            case .eraserTool, .vectorEraserTool: return .iconNotesEraser
            case .lassoTool: return .iconNotesSelection
            case .lineWidthTool: return nil
            case .splitTime: return .iconNotesChrono
            case .colorTool: return .iconNotesColor
            case .changeColorTool: return .iconChangeColor
            case .iconoDropdownTool: return .iconIconodropdown
            case .eraserDropdownTool: return .iconNotesEraser
            
        }
    }
    
    var descriptiveName: String {
        switch type {
            case .inkingTool:
                switch tool {
                    case let inkTool as PKInkingTool: return inkTool.inkType == .marker ? .marker : .pen
                    default: return .pen
                }

            case .inkingCorrectorTool: return .corrector
            case .eraserTool, .vectorEraserTool: return .eraser
            case .lassoTool: return .lasso
            case .lineWidthTool: return .lineWidth
            case .splitTime: return .split
            case .colorTool: return .changeColor
            case .changeColorTool: return .changeColor
            case .iconoDropdownTool: return .icons
            case .eraserDropdownTool: return .eraser
            
        }
    }

    var iconStroke: Image? {
        switch type {
            case .inkingTool:
                switch tool {
                    case let inkTool as PKInkingTool: return inkTool.inkType == .marker ? .iconNotesMarkerStroke : .iconNotesPencilStroke
                    default: return .iconNotesPencilStroke
                }

            case .inkingCorrectorTool: return .iconNotesCorrectorStroke
            case .eraserTool, .vectorEraserTool: return .iconNotesEraser
            case .changeColorTool: return nil
            case .iconoDropdownTool: return nil
            case .eraserDropdownTool: return .iconNotesEraser
           
            default: return nil
        }
    }

    var selectedColorValue: Color? {
        switch type {
            case .inkingTool, .inkingCorrectorTool:
                switch tool {
                    case let inkTool as PKInkingTool: return Color(inkTool.color)
                    default: return nil
                }
            case .changeColorTool: return nil
            case .iconoDropdownTool: return nil
            case .eraserDropdownTool: return nil
           
            default: return nil
        }
    }

    mutating func toogleIsActive() {
        if isSelectable {
            isActive = !isActive
        }
    }

    mutating func updateSelectedSizeValue(_ index: Int) {
        indexSizeSelectedValue = index

        if type == .inkingTool || type == .inkingCorrectorTool || type == .eraserTool || type == .vectorEraserTool || type == .eraserDropdownTool {
            switch tool {
                case var inkTool as PKInkingTool:
                    if let inkToolWidth = sizes[safe: indexSizeSelectedValue] {
                        inkTool.width = inkToolWidth
                        tool = inkTool
                    } else if let inkToolWidth = sizes.first {
                        inkTool.width = inkToolWidth
                        tool = inkTool
                    }

                case var eraserTool as PKEraserTool:
                    if let eraserToolWidth = sizes[safe: indexSizeSelectedValue] {
                        eraserTool.width = eraserToolWidth
                        tool = eraserTool
                    } else if let eraserToolWidth = sizes.first {
                        eraserTool.width = eraserToolWidth
                        tool = eraserTool
                    }

                default: break
            }
        }
    }

    // MARK: - Methods -
    func copyUpdated(with value: AnyHashable? = nil, index: Int? = nil) -> CanvasTool {
        var canvasToolUpdated = self

        switch canvasToolUpdated.type {
            case .inkingTool, .inkingCorrectorTool, .eraserTool, .vectorEraserTool, .eraserDropdownTool:
                canvasToolUpdated = copyUpdatedPKTool(value: value,
                                                      indexSizeSelected: index)

            case .lineWidthTool:
                if let index {
                    canvasToolUpdated.indexSizeSelectedValue = index
                }

            default: break
        }

        return canvasToolUpdated
    }

    // MARK: - Private Methods -
    private func copyUpdatedPKTool(value: AnyHashable?, indexSizeSelected: Int? = nil) -> CanvasTool {
        var canvasToolUpdated = self

        switch canvasToolUpdated.tool {
            case let inkTool as PKInkingTool:
                canvasToolUpdated.tool = copyUpdatedInkingTool(canvasToolUpdated,
                                                               inkTool: inkTool,
                                                               value: value)

            case let eraserTool as PKEraserTool:
                if let indexSizeSelected {
                    canvasToolUpdated.indexSizeSelectedValue = indexSizeSelected
                }
                canvasToolUpdated.tool = copyUpdatedEraserTool(canvasToolUpdated,
                                                               eraserTool: eraserTool)

            default: break
        }

        return canvasToolUpdated
    }

    private func copyUpdatedInkingTool(_ canvasTool: CanvasTool, inkTool: PKInkingTool, value: AnyHashable?) -> PKTool {
        var inkingToolUpdated = inkTool

        if let inkToolWidth = canvasTool.sizes[safe: canvasTool.indexSizeSelectedValue] {
            inkingToolUpdated.width = inkToolWidth
        }

        switch value?.base {
            case let color as Color:
                inkingToolUpdated.color = color.uiColor()

            default: break
        }

        return inkingToolUpdated
    }

    private func copyUpdatedEraserTool(_ canvasTool: CanvasTool, eraserTool: PKEraserTool) -> PKTool {
        var eraserToolUpdated = eraserTool

        if let eraserToolWidth = canvasTool.sizes[safe: canvasTool.indexSizeSelectedValue] {
            eraserToolUpdated.width = eraserToolWidth
        }

        return eraserToolUpdated
    }
}

// MARK: - PKTool Codable -
struct CodablePKTool: Codable {
    var type: CanvasToolType
    var inkType: PKInkingTool.InkType?
    var color: Color?
    var width: CGFloat?
    var eraserType: String?

    var toTool: PKTool? {
        switch type {
            case .inkingTool, .inkingCorrectorTool:
                guard let inkType,
                      let color,
                      let width else { return nil }
                return PKInkingTool(inkType,
                                    color: color.uiColor(),
                                    width: width)

            case .eraserTool, .eraserDropdownTool:
                // If eraserType is explicitly stored as "vector", restore a vector eraser
                if eraserType == "vector" {
                    return PKEraserTool(.vector)
                }
                // Default: pixel (fixedWidthBitmap) eraser
                guard let width else { return nil }
                return PKEraserTool(.fixedWidthBitmap,
                                    width: width)

            case .vectorEraserTool:
                return PKEraserTool(.vector)

            case .lassoTool:
                return PKLassoTool()
            
            case .colorTool:
                return nil
            
            case .changeColorTool:
                    return nil
            
            case .iconoDropdownTool:
                return nil

            default:
                return nil
        }
    }

    init(_ tool: PKTool,
         toolType: CanvasToolType) {
        self.type = toolType

        switch tool {
            case let inkTool as PKInkingTool:
                inkType = inkTool.inkType
                color = inkTool.color.toColor()
                width = inkTool.width

            case let eraserTool as PKEraserTool:
                width = eraserTool.width
                // Preserve the eraser type so it survives Codable round-trip
                eraserType = (eraserTool.eraserType == .vector) ? "vector" : "pixel"
                break

            case _ as PKLassoTool:
                break

            default: break
        }
    }
}

// MARK: - AnyCodable  AnyHashableCodable -
struct AnyCodable: Codable {
    var value: AnyHashable

    init(_ value: AnyHashable) {
        self.value = value
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let intValue = try? container.decode(Int.self) {
            self.init(intValue)
        } else if let stringValue = try? container.decode(String.self) {
            self.init(stringValue)
        } else if let cgFloatValue = try? container.decode(CGFloat.self) {
            self.init(cgFloatValue)
        } else if let doubleValue = try? container.decode(Double.self) {
            self.init(doubleValue)
        } else if let colorValue = try? container.decode(Color.self) {
            self.init(colorValue)
        } else {
            throw DecodingError.dataCorruptedError(
                in: container, debugDescription: "Unsupported type"
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        if let intValue = value as? Int {
            try container.encode(intValue)
        } else if let stringValue = value as? String {
            try container.encode(stringValue)
        } else if let cgFloatValue = value as? CGFloat {
            try container.encode(cgFloatValue)
        } else if let doubleValue = value as? Double {
            try container.encode(doubleValue)
        } else if let colorValue = value as? Color {
            try container.encode(colorValue)
        } else {
            // Add more cases for other types you want to support
            // or throw an error if you encounter an unsupported type
            throw EncodingError.invalidValue(
                value, EncodingError.Context(
                    codingPath: container.codingPath,
                    debugDescription: "Unsupported type"
                )
            )
        }
    }
}
