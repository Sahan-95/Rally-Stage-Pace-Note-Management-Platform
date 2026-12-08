// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct CanvasView: View {
    @ObservedObject private var canvasViewData: CanvasViewData
    private var currentTool: Binding<CanvasTool>
    private var magicButtonTool: Binding<CanvasTool?>
    private var pendingIconStamp: Binding<UIImage?>
    private var recolorColor: Binding<UIColor?>
    private var canvasSize: CGSize
    
    init(
        canvasData: CanvasViewData,
        currentTool: Binding<CanvasTool>,
        magicButtonTool: Binding<CanvasTool?>,
        pendingIconStamp: Binding<UIImage?>,
        recolorColor: Binding<UIColor?>,
        canvasSize: CGSize
    ) {
        canvasViewData = canvasData
        self.currentTool = currentTool
        self.magicButtonTool = magicButtonTool
        self.pendingIconStamp = pendingIconStamp
        self.recolorColor = recolorColor
        self.canvasSize = canvasSize
    }

    var body: some View {
        UICanvasView(id: canvasViewData.id,
                     canvasTool: currentTool,
                     magicButtonTool: magicButtonTool,
                     drawingData: $canvasViewData.canvasRendition,
                     imageData: $canvasViewData.canvasImage,
                     pendingIconStamp: pendingIconStamp,
                     iconStamps: $canvasViewData.iconStamps,
                     recolorColor: recolorColor,
                     splitActions: canvasViewData.splitActions,
                     canvasSize: canvasSize)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }
}

struct CanvasView_Previews: PreviewProvider {
    @State static private var currentTool = CanvasTool(type: .inkingTool)
    @State static private var magicButtonTool: CanvasTool? = CanvasTool(type: .inkingTool)
    @State static private var pendingIconStamp: UIImage? = nil
    @State static private var recolorColor: UIColor? = nil
    @State static private var canvasRendition = PKDrawing()

    static var previews: some View {
        Text("CANVAS")
        CanvasView(
            canvasData: .init(
                id: UUID(),
                canvasRendition: PKDrawing(),
                canvasImage: Data(),
                splitActions: .init(
                    removeSplit: { id in

                    },
                    addSplit: { pageId, touchPoint in

                    },
                    moveSplit: { split, pageId, touchPoint in

                    },
                    isAddSplitTapped: { false }
                )
            ),
            currentTool: $currentTool,
            magicButtonTool: $magicButtonTool,
            pendingIconStamp: $pendingIconStamp,
            recolorColor: $recolorColor,
            canvasSize: CGSizeZero
        )
    }
}
