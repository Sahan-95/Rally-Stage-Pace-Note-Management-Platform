// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SplitTimeView: View {
    // MARK: - Public properties
    var splitIsAdding: Bool = false
    var split: SplitTimeConfiguration
    var contentSize: CGSize
    var lineHeight: CGFloat
    var onTapped: (_ split: SplitTimeConfiguration) -> Void
    var onDelete: (_ id: UUID) -> Void
    var onMove: (_ split: SplitTimeConfiguration, _ newPosition: CGPoint) -> Void
    
    @State private var position: CGPoint = .zero
    @State private var dragStartPosition: CGPoint = .zero
    @State private var isDragging: Bool = false

    // MARK: - View body
    var body: some View {
        rectangle
        .position(x: position.x + .circleSize / 2, y: position.y + .circleSize / 2)
        .onAppear {
            position = initialPosition
            dragStartPosition = initialPosition
        }
        .onChange(of: split.lastUpdate) {
            guard !isDragging else { return }
            position = initialPosition
            dragStartPosition = initialPosition
        }
        .gesture(
                DragGesture()
                .onChanged { value in
                    if !isDragging {
                        isDragging = true
                        dragStartPosition = position
                    }
                    position = limitedPosition(
                        x: dragStartPosition.x + value.translation.width,
                        y: dragStartPosition.y + value.translation.height
                    )
                }
                .onEnded { _ in
                    isDragging = false
                    dragStartPosition = position
                    onMove(split, position)
                }
        )
    }

    private var initialPosition: CGPoint {
        let fallbackY = max(0, CGFloat(split.lineNumber) * lineHeight)
        return limitedPosition(x: split.positionX, y: split.positionY ?? fallbackY)
    }

    private func limitedPosition(x: CGFloat, y: CGFloat) -> CGPoint {
        let maxX = max(0, contentSize.width - .circleSize)
        let maxY = max(0, contentSize.height - .circleSize)
        return CGPoint(x: min(max(0, x), maxX),
                       y: min(max(0, y), maxY))
    }
    
    // MARK: View variables
    private var line: some View {
        Rectangle()
            .frame(width: 2)
            .frame(maxHeight: .infinity)
            .foregroundColor(.clear)
    }

    private var rectangle: some View {
        ZStack {
            Rectangle()
                .frame(width: .circleSize, height: .circleSize)
                .foregroundColor(.clear)
                .cornerRadius(.cornerRadius)
            ZStack(alignment: .center) {
                Image.iconChronoFill
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(maxHeight: (.circleSize*0.9))
                    .foregroundColor(.colorGreenPDF)
                    .padding(.vertical, .paddingIcon)
                
                VStack {
                    Text("")
                        .font(.bold14)
                        .foregroundColor(.clear)
                    Text(String.split)
                        .font(.bold14)
                        .foregroundColor(.white)
                    Text("\(split.number)")
                        .font(.bold24)
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.vertical, .paddingIcon)
        .simultaneousGesture(
            TapGesture()
                .onEnded { _ in
                    if splitIsAdding {
                        onDelete(split.id)
                    }
                    else {
                        onTapped(split)
                    }
                }
        )
    }
}


// MARK: - Private extension CGFloat
private extension CGFloat {
    static let circleSize: CGFloat = 90
    static let cornerRadius: CGFloat = 8
    static let paddingIcon: CGFloat = 5
}

struct SplitTimeView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                SplitTimeView(
                    split: .init(
                        pageId: .init(),
                        number: 2,
                        lineNumber: 0,
                        pageNumber: 0,
                        positionX: 0
                    ),
                    contentSize: CGSize(width: 1000, height: 2000),
                    lineHeight: 200,
                    onTapped: { id in },
                    onDelete: { id in },
                    onMove: { id, offset in }
                )
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
