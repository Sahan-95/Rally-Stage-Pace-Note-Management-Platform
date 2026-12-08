// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct ToolbarActionButton: View {
    // MARK: - Public properties
    var toolAction: ToolbarAction
    var currentCanvasTool: CanvasTool? = nil
    var backgroundDefaultColor: Color = .white
    var backgroundSelectedColor: Color = .colorPrimary
    var action: ((ToolbarAction) -> Void)? = nil

    // MARK: - Private properties
    private var foregroundColor: Color {
        toolAction.isActive ? .white : .colorTextTabbar
    }

    private var foregroundCurrentToolColor: Color {
        toolAction.isActive ? .white : (currentCanvasTool?.selectedColorValue ?? .colorTextTabbar)
    }

    private var backgroundColor: Color {
        toolAction.isActive ? backgroundSelectedColor : backgroundDefaultColor
    }

    
    // MARK: - View body
    var body: some View {
        Button {
            manageToolbarActionPressed(toolAction)
            action?(toolAction)
        } label: {
            VStack(spacing: 0) {
                switch toolAction.type {
                    case .toolsSelector:
                        toolsSelectorIconView

                    default:
                        defaultIconView
                            .padding(.iconPadding)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(
            maxHeight: fixedWindowSize.proportionalHeight(with: .heightSize)
        )
        .background(backgroundColor)
        .cornerRadius(.cornerRadius)
    }

    private var defaultIconView: some View {
        if let icon = toolAction.icon {
            return icon
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .foregroundColor(foregroundColor)
                .frame(
                    minWidth: fixedWindowSize.proportionalWidth(with: .iconWidth),
                    minHeight: fixedWindowSize.proportionalHeight(with: .iconHeight)
                )
                .asAnyView
        } else {
            return EmptyView().asAnyView
        }
    }

    private var toolsSelectorIconView: some View {
        if let icon = currentCanvasTool?.icon {
            return ZStack(alignment: .bottom) {
                icon
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .foregroundColor(foregroundCurrentToolColor)
                .padding(.bottom, .iconPadding * 2)

                Image.iconNavigationNext
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(maxHeight: 18)
                    .foregroundColor(foregroundColor)
                    .rotationEffect(.degrees(toolAction.isActive ? -90 : 90))
                    .animation(.linear, value: toolAction.isActive)
                    .padding(.bottom, toolAction.isActive ? -2 : 4)
            }
            .padding(.top, .iconPadding)
            .padding(.horizontal, .iconPadding)
            .asAnyView
        } else {
            return EmptyView().asAnyView
        }
    }

    private func manageToolbarActionPressed(_ toolbarAction: ToolbarAction) {
        // Hide tool droopdown when action pressed
        onShowDropDown(nil)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 94
    static let widthSize: CGFloat = 94
    static let iconHeight: CGFloat = 50
    static let iconWidth: CGFloat = 50
    static let cornerRadius: CGFloat = 8
    static let iconPadding: CGFloat = 10
}

struct ToolbarActionButton_Previews: PreviewProvider {
    static private let currentCanvasToolPen = CanvasTool(id: "1",
                                                         type: .inkingTool,
                                                         tool: PKInkingTool(.pen,
                                                                            color: Color.black.uiColor(),
                                                                            width: Constants.pencilMinSize),
                                                         values: [Color.black, Color.red, Color.blue, Color.green],
                                                         sizes: Constants.pencilSizes,
                                                         indexSizeSelectedValue: Constants.pencilMinSizeIndex,
                                                         isSelectable: true,
                                                         isActive: true)
    static private let currentCanvasToolMarker = CanvasTool(
        id: "2",
        type: .inkingTool,
        tool: PKInkingTool(.marker,
                           color: .red,
                           width: Constants.markerMinSize),
        values: [Color.red, Color.blue, Color.green, Color.yellow],
        sizes: Constants.markerSizes,
        indexSizeSelectedValue: Constants.markerMinSizeIndex,
        isSelectable: true
    )

    static private let currentCanvasToolCorrector = CanvasTool(id: "3",
                                                               type: .inkingCorrectorTool,
                                                               tool: PKInkingTool(.pen,
                                                                                  color: Color.toolCorrectorWhite.uiColor(),
                                                                                  width: Constants.correctorMaxSize),
                                                               indexSelectedValue: Constants.correctorDefaultColorIndex,
                                                               values: [Color.toolCorrectorGray, Color.toolCorrectorWhite, Color.toolCorrectorSepia],
                                                               sizes: Constants.correctorSizes,
                                                               indexSizeSelectedValue: Constants.correctorDefaultSizeIndex,
                                                               isSelectable: true)

    static private let currentCanvasToolEraser = CanvasTool(id: "4",
                                                            type: .vectorEraserTool,
                                                            tool: PKEraserTool(.vector),
                                                            values: [],
                                                            isSelectable: true)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    ToolbarActionButton(
                        toolAction: ToolbarAction(type: .magicButtons)
                    )
                    
                    ToolbarActionButton(
                        toolAction: ToolbarAction(type: .gps)
                    )
                    
                    ToolbarActionButton(
                        toolAction: ToolbarAction(type: .managePages)
                    )
                    
                    ToolbarActionButton(
                        toolAction: ToolbarAction(type: .redo)
                    )
                    
                    ToolbarActionButton(
                        toolAction: ToolbarAction(type: .settings)
                    )
                    
                    HStack(spacing: 20) {
                        ToolbarActionButton(
                            toolAction: ToolbarAction(type: .toolsSelector),
                            currentCanvasTool: currentCanvasToolPen
                        )
                        
                        ToolbarActionButton(
                            toolAction: ToolbarAction(type: .toolsSelector),
                            currentCanvasTool: currentCanvasToolMarker
                        )
                        
                        ToolbarActionButton(
                            toolAction: ToolbarAction(type: .toolsSelector),
                            currentCanvasTool: currentCanvasToolCorrector
                        )
                        
                        ToolbarActionButton(
                            toolAction: ToolbarAction(type: .toolsSelector),
                            currentCanvasTool: currentCanvasToolEraser
                        )
                    }
                    
                    ToolbarActionButton(
                        toolAction: ToolbarAction(type: .undo)
                    )
                }
                .padding(.iconPadding)
            }
            .background(Color.colorBackgroundGrayDarkerLight)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
