// Copyright ©2023 Rally Solutions. All rights reserved.
 
import SwiftUI
import PencilKit
 
// MARK: - PencilColorOption
/// Represents a selectable color for pencil/marker tools.
struct PencilColorOption: Identifiable {
    let id: Int
    let color: Color
    let uiColor: UIColor
    let displayName: String

    static let penDefaults: [PencilColorOption] = [
        PencilColorOption(id: 0, color: .black,                       uiColor: .black,        displayName: "Black"),
        PencilColorOption(id: 1, color: .red,                         uiColor: .systemRed,    displayName: "Red"),
        PencilColorOption(id: 2, color: .blue,                        uiColor: .systemBlue,   displayName: "Blue"),
        PencilColorOption(id: 3, color: Color(uiColor: .systemGreen), uiColor: .systemGreen,  displayName: "Green"),
    ]

    static let markerDefaults: [PencilColorOption] = [
        PencilColorOption(id: 0, color: .red,                         uiColor: .systemRed,    displayName: "Red"),
        PencilColorOption(id: 1, color: .blue,                        uiColor: .systemBlue,   displayName: "Blue"),
        PencilColorOption(id: 2, color: Color(uiColor: .systemGreen), uiColor: .systemGreen,  displayName: "Green"),
        PencilColorOption(id: 3, color: .yellow,                      uiColor: .systemYellow, displayName: "Yellow"),
    ]
}

// MARK: - PencilThicknessOption
/// Represents a selectable line thickness for pencil/marker tools.
struct PencilThicknessOption: Identifiable {
    let id: Int
    let lineWidth: CGFloat
    let displayName: String

    static let penDefaults: [PencilThicknessOption] = {
        let sizes = Constants.pencilSizes
        return [
            PencilThicknessOption(id: 0, lineWidth: sizes[safe: 0] ?? 2,  displayName: "Fine"),
            PencilThicknessOption(id: 1, lineWidth: sizes[safe: 1] ?? 4,  displayName: "Medium"),
            PencilThicknessOption(id: 2, lineWidth: sizes[safe: 2] ?? 6,  displayName: "Broad"),
            PencilThicknessOption(id: 3, lineWidth: sizes[safe: 3] ?? 10, displayName: "Max"),
        ]
    }()

    static let markerDefaults: [PencilThicknessOption] = {
        let sizes = Constants.markerSizes
        return [
            PencilThicknessOption(id: 0, lineWidth: sizes[safe: 0] ?? 4,  displayName: "Fine"),
            PencilThicknessOption(id: 1, lineWidth: sizes[safe: 1] ?? 8,  displayName: "Medium"),
            PencilThicknessOption(id: 2, lineWidth: sizes[safe: 2] ?? 12, displayName: "Broad"),
            PencilThicknessOption(id: 3, lineWidth: sizes[safe: 3] ?? 18, displayName: "Max"),
        ]
    }()
}

// MARK: - PencilColorThicknessOption
/// Represents a combined color + line thickness (legacy, kept for backward compatibility).
struct PencilColorThicknessOption: Identifiable {
    let id: Int
    let color: Color
    let uiColor: UIColor
    let lineWidth: CGFloat
    let displayName: String
    

    // MARK: Pen presets  (black → thinnest … green → thickest)
    static let penDefaults: [PencilColorThicknessOption] = {
        let sizes = Constants.pencilSizes
        return [
            PencilColorThicknessOption(id: 0, color: .black,                       uiColor: .black,        lineWidth: sizes[safe: 0] ?? 2,  displayName: "Black – Fine"),
            PencilColorThicknessOption(id: 1, color: .red,                         uiColor: .systemRed,    lineWidth: sizes[safe: 1] ?? 4,  displayName: "Red – Medium"),
            PencilColorThicknessOption(id: 2, color: .blue,                        uiColor: .systemBlue,   lineWidth: sizes[safe: 2] ?? 6,  displayName: "Blue – Broad"),
            PencilColorThicknessOption(id: 3, color: Color(uiColor: .systemGreen), uiColor: .systemGreen,  lineWidth: sizes[safe: 3] ?? 10, displayName: "Green – Max"),
        ]
    }()

    // MARK: Marker / highlighter presets  (red → thinnest … yellow → thickest)
    static let markerDefaults: [PencilColorThicknessOption] = {
        let sizes = Constants.markerSizes
        return [
            PencilColorThicknessOption(id: 0, color: .red,                         uiColor: .systemRed,    lineWidth: sizes[safe: 0] ?? 4,  displayName: "Red – Fine"),
            PencilColorThicknessOption(id: 1, color: .blue,                        uiColor: .systemBlue,   lineWidth: sizes[safe: 1] ?? 8,  displayName: "Blue – Medium"),
            PencilColorThicknessOption(id: 2, color: Color(uiColor: .systemGreen), uiColor: .systemGreen,  lineWidth: sizes[safe: 2] ?? 12, displayName: "Green – Broad"),
            PencilColorThicknessOption(id: 3, color: .yellow,                      uiColor: .systemYellow, lineWidth: sizes[safe: 3] ?? 18, displayName: "Yellow – Max"),
        ]
    }()
 
    /// Returns the correct preset list for the given PencilKit ink type.
    static func presets(for inkType: PKInkingTool.InkType) -> [PencilColorThicknessOption] {
        switch inkType {
        case .marker: return markerDefaults
        default:      return penDefaults
        }
    }

    // MARK: - Independent color options
    static func colorOptions(for inkType: PKInkingTool.InkType) -> [PencilColorOption] {
        switch inkType {
        case .marker: return PencilColorOption.markerDefaults
        default:      return PencilColorOption.penDefaults
        }
    }

    // MARK: - Independent thickness options
    static func thicknessOptions(for inkType: PKInkingTool.InkType) -> [PencilThicknessOption] {
        switch inkType {
        case .marker: return PencilThicknessOption.markerDefaults
        default:      return PencilThicknessOption.penDefaults
        }
    }
}
