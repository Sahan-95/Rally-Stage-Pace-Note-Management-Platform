// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct PDFStageInfoRatingView: View {
    var rating: RatingViewData
    let rowIndex: Int

    private let numberOfColumns = 2
    private let alternatingRowColors: [Color] = [.white, .colorBackgroundLightest]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<numberOfColumns, id: \.self) { columnIndex in
                let isEvenRow = rowIndex % 2 == 0
                let backgroundColor = isEvenRow ? alternatingRowColors[0] : alternatingRowColors[1]

                Text(columnIndex == 0 ? rating.key : rating.value)
                    .font(.bold10)
                .foregroundColor(columnIndex == 0 ? .colorTextTabbar : .colorPrimary)
                .textCase(.uppercase)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .padding(.horizontal)
                .background(backgroundColor)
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

struct PDFStageInfoRatingView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            ZStack {
                Image.imageSplashBack
                    .resizable()
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
                    .edgesIgnoringSafeArea(.vertical)

                PDFStageInfoRatingsView(
                    ratings: stageInfoRatings
                )
                .padding()
            }
            .frame(
                width: Constants.pdfImageRect.width,
                height: Constants.pdfImageRect.height,
                alignment: .top
            )
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
