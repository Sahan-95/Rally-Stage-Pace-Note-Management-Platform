// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct CanvasPageView: View {
    // MARK: - Public properties
    var canvasState: CanvasState
    var canvas: CanvasView
    var currentIndex: Int
    var canvasCount: Int
    var pageCounterAlignment: Alignment
    var pageCounterDirection: PageCounterType

    private var linesPadding: CGFloat {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                16
            case iPadSizes.big.rawValue...:
                20
            default:
                16
        }
    }

    private var textFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                .bold20
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                .bold24
            case iPadSizes.big.rawValue...:
                .bold28
            default:
                .bold24
        }
    }

    // MARK: - Private properties
    private var counterText: String {
        switch pageCounterDirection {
            case .backward:
                "\(canvasCount - (currentIndex - 1)) / \(canvasCount)"
            case .foward:
                "\(currentIndex == 0 ? 1 : currentIndex) / \(canvasCount)"
        }
    }
    
    // MARK: - Private properties
    @State private var animate = false
    @State private var backgroundColor: Color = Color.colorGreen
    
    // MARK: - View body
    var body: some View {
        ZStack(alignment: pageCounterAlignment) {
            canvas
            VStack () {
                Text(counterText)
                    .font(textFont)
                    .foregroundColor(.black)
                    .padding(.horizontal, linesPadding)
                    .padding(.top, (linesPadding*0.4))
                    .padding(.bottom, (linesPadding*0.4))
                    .background(backgroundColor.opacity(self.animate ? 0.0 : 1.0))
                    .onAppear() {
                        if canvasState.comeFromPreviousPage {
                            self.backgroundColor = Color.colorGreen
                        }
                        else {
                            self.backgroundColor = Color.colorPrimary
                        }
                        DispatchQueue.main.async {
                            withAnimation(Animation.spring().speed(0.05)) {
                                self.animate.toggle()
                            }
                        }
                    }
                    .onDisappear() {
                        self.animate = false
                    }
                    .cornerRadius(.cornerRadius)
            }
            .padding(.all, 2)
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
}

struct CanvasPageView_Previews: PreviewProvider {
    @State static private var currentTool = CanvasTool(type: .inkingTool)
    @State static private var magicButtonTool: CanvasTool? = CanvasTool(type: .inkingTool)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                CanvasPageView(
                    canvasState: .init(viewSafeAreaSize: .init(top: 20, leading: 0, bottom: 24, trailing: 0)),
                    canvas: .init(
                        canvasData: .init(
                            id: UUID(),
                            canvasRendition: PKDrawing(),
                            canvasImage: Data(),
                            splitActions: .init(
                                removeSplit: { id in

                                },
                                addSplit: { pageId, touchPoint in

                                },
                                moveSplit: { split, pageId, touchPoint in },
                                isAddSplitTapped: {false}
                            )
                        ),
                        currentTool: $currentTool,
                        magicButtonTool: $magicButtonTool,
                        pendingIconStamp: .constant(nil),
                        recolorColor: .constant(nil),
                        canvasSize: CGSizeZero
                    ),
                    currentIndex: 1,
                    canvasCount: 8,
                    pageCounterAlignment: .bottomTrailing,
                    pageCounterDirection: .foward
                )
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
