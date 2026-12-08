// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct CanvasScrollView: View {
    // MARK: - View objects
    @ObservedObject var notesState: NotesState
    @ObservedObject var canvasState: CanvasState

    private var bottomSpancig: CGFloat {
        if let verticalPadding = canvasState.canvasVerticalSpacing, verticalPadding > 0 {
            verticalPadding
        } else {
            .zero
        }
    }

    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            canvasView
            
            if bottomSpancig > 0 {
                Color.colorBackgroundLightest
                    .ignoresSafeArea(.all, edges: .bottom)
                    .frame(height: bottomSpancig)
                    .zIndex(2)
            }
        }
    }

    // MARK: - Private views
    private var canvasView: some View {
        GeometryReader { geometryProxy in
            ZStack(alignment: .topLeading) {
                // View for canvas page lines
                LinesView(
                    lineHeigth: canvasState.lineHeight(),
                    lineConfiguration: canvasState.lineConfiguration
                )
                .frame(width: canvasState.canvasPageWidth)

                // View for canvas scroll mode
                switch canvasState.scrollMode {
                    case .roll:
                        rollScroll(
                            pageHeight: canvasState.canvasPageHeight
                        )

                    case .fullPage:
                        fullPageScroll(
                            pageHeight: canvasState.canvasPageHeight
                        )
                }
            }
            .background(.white)
        }
    }

    private func rollScroll(pageHeight: CGFloat) -> some View {
        CanvasScrollRollView(
            canvasState: canvasState
        ) {
            pageCanvasView(with: pageHeight)
        }
        .frame(width: canvasState.canvasPageWidth)
    }

    private func fullPageScroll(pageHeight: CGFloat) -> some View {
        CanvasScrollFullPageView(
            canvasState: canvasState
        ) {
            pageCanvasView(with: pageHeight)
        }
    }

    private func pageCanvasView(with pageHeight: CGFloat) -> some View {
        ForEach(Array(zip(canvasState.canvases.indices, canvasState.canvases)), id: \.1.id) { index, canvas in
            VStack(spacing: 0)  {
                canvasDrawingView(
                    canvas: .init(
                        canvasData: canvas,
                        currentTool: $canvasState.currentTool,
                        magicButtonTool: $canvasState.currentMagicTool,
                        pendingIconStamp: $canvasState.pendingIconStamp,
                        recolorColor: $canvasState.recolorColor,
                        canvasSize: CGSize(width: canvasState.canvasPageWidth, height: canvasState.canvasPageHeight)
                    ),
                    currentIndex: index,
                    for: canvas.id
                )
                .frame(width: canvasState.canvasPageWidth,
                       height: pageHeight - .separatorPageLineWidth)

                // Pages separator view
                Rectangle()
                    .fill(Color.grayDarkest)
                    .frame(height: .separatorPageLineWidth)
            }
            .id(canvas.id)
        }
    }

    private func canvasDrawingView(canvas: CanvasView, currentIndex: Int, for canvasId: UUID) -> some View {
        ZStack {
            CanvasPageView(
                canvasState: canvasState,
                canvas: canvas,
                currentIndex: currentIndex + 1,
                canvasCount: canvasState.canvases.count,
                pageCounterAlignment: canvasState.pageCounterPosition,
                pageCounterDirection: canvasState.pageCounterDirection
            )

            SplitsView(
                splitIsAdding: canvasState.isAddSplitTapped,
                lineHeigth: canvasState.lineHeight(),
                contentHeight: canvasState.canvasPageHeight,
                lineConfiguration: canvasState.lineConfiguration,
                splits: canvasState.splitsByPageId(
                    pageId: canvasId
                )
            ) { split in
                // OnTapped
                notesState.onSplitTapped(split)
            } onDelete: { id in
                withAnimation {
                    canvasState.removeSplit(id: id)
                }
            } onMove: { split, point in
                canvasState.moveSplit(split: split, pageId: split.pageId, touchPoint: point)
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let separatorPageLineWidth: CGFloat = 2
}

struct CanvasScrollView_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            CanvasScrollView(
                notesState: notesState,
                canvasState: canvasState
            )
        }
    }
}
