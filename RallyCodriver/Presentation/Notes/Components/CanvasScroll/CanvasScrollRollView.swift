// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit
import UIKit

struct CanvasScrollRollView<Content: View>: View {
    // MARK: - View objects
    @ObservedObject var canvasState: CanvasState

    // MARK: Private Properties
    @State private var isContentDragging = false
    private let content: Content
    

    // MARK: - Initialize -
    init(
        canvasState: CanvasState,
        content: () -> Content
    ) {
        self.canvasState = canvasState
        self.content = content()
    }

    // MARK: - View body
    var body: some View {
        ScrollViewReader { scrollProxy in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    content
                        .gesture(
                            DragGesture(minimumDistance: .dragMinimumDistance)
                                .onChanged { _ in
                                    isContentDragging = true
                                }
                                .onEnded { value in
                                    isContentDragging = false
                                }
                        )
                }
                .offset(y: -canvasState.pageCurrentOffset)
            }
            .scrollDisabled(true)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: .dragMinimumDistance)
                .onEnded { value in
                    guard isContentDragging else { return }

                    // Descartar gestos de arrastre horizontal
                    guard abs(value.startLocation.y - value.location.y) >= .dragMinimumDistance else { return }

                    // Calcular cuántas líneas deben desplazarse y su tamaño
                    let scrollableLinesSize = canvasState.canvasScrollableLinesSize()

                    // Calcular el nuevo índice de página al que desplazarse, si se desplaza hacia arriba o hacia abajo
                    let nextLineOffset = scrollableLinesSize * ((value.startLocation.y > value.location.y) ?  1 : -1)
                    canvasState.updateCurrentPage(to: canvasState.pageCurrentOffset + nextLineOffset)
                }
        )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let dragMinimumDistance: CGFloat = 80
}

// MARK: - Preview View
struct CanvasRollView_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            CanvasScrollRollView(
                canvasState: canvasState
            ) {
                Text("Test view")
            }
        }
    }
}
