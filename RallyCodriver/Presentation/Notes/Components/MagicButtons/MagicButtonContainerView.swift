// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct MagicButtonContainerView: View {
    // MARK: - View objects
    @ObservedObject var canvasState: CanvasState

    // MARK: - Public properties
    var magicButtons: [CanvasTool]
    var maxTopPosition: CGFloat = 0
    
    // MARK: - Private properties
    @State private var position: CGPoint = CGPoint(x: 0, y: 0)
    @State private var offset = CGSize.zero
    @State private var viewHeight: CGFloat = 0
    @State private var isLeftyMode: Bool = false
    @State private var isPressed = false

    private var componentXPosition: CGFloat {
        let screenSize: CGSize

        switch canvasState.settingsOrientation {
            case .landscape:
                screenSize = UIScreen.main.landscapeSize
            case .portrait:
                screenSize = UIScreen.main.portraitSize
        }

        let componentWidth = (screenSize.proportionalWidth(with: .widthSize) / 2) + .componentPadding
        return isLeftyMode ? screenSize.width - componentWidth : componentWidth
    }
    
    private var minYposition: CGFloat {
        maxTopPosition + (viewHeight / 2)
    }
    
    private var maxYposition: CGFloat {
        windowSize.height - (viewHeight / 2) - .barsHeightSize
    }
    
    private var corners: UIRectCorner {
        isLeftyMode ? [.topLeft, .bottomLeft] : [.topRight, .bottomRight]
    }

    private var windowSize: CGSize {
        switch canvasState.settingsOrientation {
            case .landscape:
                return orientedWindowSize

            case .portrait:
                return fixedWindowSize
        }
    }

    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(zip(magicButtons.indices, magicButtons)), id: \.0) { index, magicButton in
                magicButtonView(magicButton, index: index)
            }
            
            Image.iconNotesBars
                .resizable()
                .frame(
                    width: windowSize.proportionalWidth(with: .barsWidthSize),
                    height: windowSize.proportionalHeight(with: .barsHeightSize)
                )
                .padding(.vertical, .padding)
        }
        .onAppear {
            position = CGPoint(x: componentXPosition,
                               y: windowSize.height / 2)
        }
        .frame(
            width: windowSize.proportionalWidth(with: .widthSize)
        )
        .padding(.all, .componentPadding)
        .background {
            GeometryReader { geometry in
                Color.grayMediumDark.opacity(CGFloat.backgroundOpacity)
                updateViewHeight(geometry)
            }
        }
        .cornerRadius(.cornerRadius,
                      corners: corners)
        .position(position)
        .offset(offset)
        .simultaneousGesture(
            DragGesture(minimumDistance: 10)
                .onChanged { gesture in
                    calculateMovement(for: gesture)
                }
                .onEnded { gesture in
                    calculatePositionY(for: gesture)
                    offset = CGSize.zero
                    calculatePositionX(for: gesture)
                }
        )
    }

    private func magicButtonView(_ canvasTool: CanvasTool, index: Int) -> some View {
        MagicButtonView(toolSelected: $canvasState.currentMagicTool,
                        toolAction: canvasTool) {
            canvasState.updateMagicButtonTool($0)
        }
        .frame(width: windowSize.proportionalWidth(with: .magicButtonWidthSize),
               height: windowSize.proportionalHeight(with: .magicButtonHeightSize))
        .padding(.vertical, .padding)
    }
    
    // MARK: Private functions
    private func calculateMovement(for gesture: DragGesture.Value) {
        offset = gesture.translation
        isLeftyMode = isLeftyMode(for: gesture)
    }
    
    private func calculatePositionY(for gesture: DragGesture.Value) {
        var positionY = position.y + gesture.translation.height
        if positionY > maxYposition {
            positionY = maxYposition
        } else if positionY < minYposition {
            positionY = minYposition
        }
        
        position.y = positionY
    }
    
    private func calculatePositionX(for gesture: DragGesture.Value) {
        isLeftyMode = isLeftyMode(for: gesture)
        position.x = componentXPosition
    }
    
    private func isLeftyMode(for gesture: DragGesture.Value) -> Bool {
        gesture.location.x >= windowSize.width / 2
    }
    
    private func updateViewHeight(_ geometry: GeometryProxy) -> EmptyView {
        DispatchQueue.main.async {
            viewHeight = geometry.size.height
        }
        
        return EmptyView()
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let widthSize: CGFloat = 120
    static let magicButtonWidthSize: CGFloat = 100
    static let magicButtonHeightSize: CGFloat = 100
    static let barsWidthSize: CGFloat = 46
    static let barsHeightSize: CGFloat = 22
    static let cornerRadius: CGFloat = 32
    static let padding: CGFloat = 8
    static let componentPadding: CGFloat = 4
    static let backgroundOpacity: CGFloat = 0.3
}

struct MagicButtonContainerView_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            MagicButtonContainerView(
                canvasState: canvasState,
                magicButtons: [
                    CanvasTool(type: .eraserTool,
                               tool: PKEraserTool(.fixedWidthBitmap,
                                                  width: Constants.eraserSizes[2]),
                               values: []),
                    CanvasTool(type: .inkingTool,
                               tool: PKInkingTool(.marker,
                                                  color: .yellow,
                                                  width: Constants.markerSizes[2]),
                               values: []),
                    CanvasTool(type: .inkingTool,
                               tool: PKInkingTool(.pen,
                                                  color: .red,
                                                  width: Constants.pencilSizes[1]),
                               values: []),
                    CanvasTool(type: .splitTime,
                               values: [])
                ]
            )
        }
    }
}
