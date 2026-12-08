// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct CanvasScrollFullPageView<Content: View>: View {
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
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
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
            }
            .scrollDisabled(true)
            .scrollBounceBehavior(.basedOnSize)
            .onAppear {
                if let canvasId = canvasState.pageGoTo {
                    DispatchQueue.main.async {
                        withAnimation(.spring(duration: 0.3)) {
                            scrollProxy.scrollTo(canvasId)
                        }
                    }
                }
            }
            .onChange(of: canvasState.pageGoTo) {
                if let canvasId = canvasState.pageGoTo {
                    DispatchQueue.main.async {
                        withAnimation(.spring(duration: 0.3)) {
                            scrollProxy.scrollTo(canvasId)
                        }
                    }
                }
            }
            .simultaneousGesture(
                DragGesture(minimumDistance: .dragMinimumDistance)
                    .onEnded { value in
                        guard isContentDragging else { return }
                        
                        // Discard vertical drag gestures
                        guard abs(value.startLocation.x - value.location.x) >= .dragMinimumDistance else { return }

                        // Calculate new page index to scroll, if it's scroll left or right
                        let nextPageIndex = canvasState.calculateNextPage(startLocation: value.startLocation.x,
                                                                          endLocation: value.location.x)

                        canvasState.updateCurrentPage(to: nextPageIndex)
                    }
            )
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let dragMinimumDistance: CGFloat = 80
}

struct CanvasScrollFullPageView_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            CanvasScrollFullPageView(
                canvasState: .init(viewSafeAreaSize: .init(top: 20, leading: 0, bottom: 24, trailing: 0))
            ) {
                Text("Test view")
            }
        }
    }
}
