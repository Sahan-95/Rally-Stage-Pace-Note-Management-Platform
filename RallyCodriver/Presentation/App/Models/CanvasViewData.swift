// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit
import UIKit

@MainActor
class CanvasViewData: ObservableObject, Equatable {
    @Published var canvasRendition: PKDrawing
    @Published var canvasImage: Data
    @Published var iconStamps: [IconStampData]
    var id: UUID
    var splitActions: SplitActions

    init(
        id: UUID,
        canvasRendition: PKDrawing,
        canvasImage: Data,
        iconStamps: [IconStampData] = [],
        splitActions: SplitActions
    ) {
        self.id = id
        self.canvasRendition = canvasRendition
        self.canvasImage = canvasImage
        self.iconStamps = iconStamps
        self.splitActions = splitActions
    }
}

// MARK: - Copy extension
extension CanvasViewData {
    func copy() -> CanvasViewData {
        .init(
            id: self.id,
            canvasRendition: (try? PKDrawing(data: self.canvasRendition.dataRepresentation())) ?? self.canvasRendition,
            canvasImage: self.canvasImage,
            iconStamps: self.iconStamps,
            splitActions: self.splitActions
        )
    }
    
    func scale(factor: CGFloat) {
        var scaledDrawingData: Data
        if let drawing = (try? PKDrawing(data: self.canvasRendition.dataRepresentation())) {
            let canvasTransform = CGAffineTransformScale(.identity, factor, factor)
            scaledDrawingData = drawing.transformed(using: canvasTransform).dataRepresentation()
        } else {
            scaledDrawingData =  self.canvasRendition.dataRepresentation()
        }
        
        self.canvasRendition = (try? PKDrawing(data: scaledDrawingData)) ?? self.canvasRendition
    }
    
    static func == (lhs: CanvasViewData, rhs: CanvasViewData) -> Bool {
        lhs.canvasRendition == rhs.canvasRendition && lhs.canvasImage == rhs.canvasImage && lhs.id == rhs.id
    }
    
    static func != (lhs: CanvasViewData, rhs: CanvasViewData) -> Bool {
        lhs.canvasRendition != rhs.canvasRendition || lhs.canvasImage != rhs.canvasImage || lhs.id == rhs.id
    }
}

// MARK: - Image Compositing
extension CanvasViewData {
    /// Generates a composite image of the canvas drawing with icon stamps overlaid.
    /// Used for page preview thumbnails and PDF export.
    func compositeImage(in rect: CGRect, scale: CGFloat = 1.0) -> UIImage {
        let drawingImage = canvasRendition.image(from: rect, scale: scale)
        
        // If no icon stamps, just return the drawing image
        guard !iconStamps.isEmpty else { return drawingImage }
        
        // Composite drawing + icon stamps
        let renderer = UIGraphicsImageRenderer(size: rect.size)
        return renderer.image { rendererContext in
            // Draw the PKDrawing strokes
            drawingImage.draw(in: CGRect(origin: .zero, size: rect.size))
            
            // Draw each icon stamp with the same color strategy used on canvas insertion.
            for stamp in iconStamps {
                if let iconImage = UIImage(named: stamp.assetName) {
                    let stampRect = CGRect(
                        x: stamp.x,
                        y: stamp.y,
                        width: stamp.width,
                        height: stamp.height
                    )
                    if IconStampData.shouldRenderWithOriginalColor(assetName: stamp.assetName) {
                        iconImage.draw(in: stampRect)
                    } else {
                        let tintedImage = iconImage.withTintColor(.darkGray, renderingMode: .alwaysTemplate)
                        tintedImage.draw(in: stampRect)
                    }
                }
            }
        }
    }
}
