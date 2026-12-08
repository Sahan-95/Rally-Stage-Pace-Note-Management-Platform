// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct RatingView: View {
    @ObservedObject var rating: RatingViewData
    @Binding var isEditing: Bool
    let rowIndex: Int

    private let numberOfColumns = 2
    private let alternatingRowColors: [Color] = [.white, .colorBackgroundLightest]

    private var textFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold12
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold14
            case iPadSizes.big.rawValue...:
                return .bold16
            default:
                return .bold14
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<numberOfColumns, id: \.self) { columnIndex in
                let isEvenRow = rowIndex % 2 == 0
                let backgroundColor = isEvenRow ? alternatingRowColors[0] : alternatingRowColors[1]

                TextField("",
                          text: columnIndex == 0 ? $rating.key : $rating.value)
                .font(textFont)
                .foregroundColor(columnIndex == 0 ? .colorTextTabbar : .colorPrimary)
                .textCase(.uppercase)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .padding(.vertical, 4)
                .padding(.horizontal)
                .background(backgroundColor)
                .disabled(!isEditing || (columnIndex == 0 && rating.isDefault))
                .overlay(
                    RoundedRectangle(cornerRadius: 0)
                        .stroke(Color.colorTextTabbar,
                                lineWidth: 1)
                )
            }
        }
        .listRowInsets(EdgeInsets())
    }
}

struct RatingView_Previews: PreviewProvider {
    static var previews: some View {
        RatingView(
            rating: .init(key: "nivel de grip", value: "3/5"),
            isEditing: .constant(true),
            rowIndex: 0
        )
    }
}
