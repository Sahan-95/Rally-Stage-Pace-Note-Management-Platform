// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SplitsView: View {
    // MARK: - Public properties
    var splitIsAdding: Bool = false
    var lineHeigth: CGFloat
    var contentHeight: CGFloat
    var lineConfiguration: NoteLinesConfiguration
    var splits: [SplitTimeConfiguration]
    var onTapped: (_ split: SplitTimeConfiguration) -> Void
    var onDelete: (_ id: UUID) -> Void
    var onMove: (_ split: SplitTimeConfiguration, _ newPosition: CGPoint) -> Void
    
    // MARK: - View body
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                ForEach(splits, id: \.lastUpdate) { split in
                    SplitTimeView(
                        splitIsAdding: splitIsAdding,
                        split: split,
                        contentSize: geometry.size,
                        lineHeight: lineHeigth,
                        onTapped: onTapped,
                        onDelete: onDelete,
                        onMove: onMove
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: contentHeight, alignment: .topLeading)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let linesPadding: CGFloat = 16
}

struct SplitsView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            SplitsView(
                lineHeigth: 1620,
                contentHeight: 1620,
                lineConfiguration: NoteLinesConfiguration(
                    lines: 5,
                    lineWidth: 2,
                    lineColor: .grayMedium,
                    selectedColor: .grayLightest
                ),
                splits: [
                    .init(
                        pageId: .init(),
                        number: 1,
                        lineNumber: 1,
                        pageNumber: 0,
                        positionX: 0,
                        positionY: 0
                    )
                ],
                onTapped: { id in },
                onDelete: { id in },
                onMove: { id, offset in }
            )
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
