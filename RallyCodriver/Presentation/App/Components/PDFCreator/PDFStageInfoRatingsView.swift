// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct PDFStageInfoRatingsView: View {
    // MARK: - View objects
    var ratings: [RatingViewData]

    // USES FIXED SIZES BECOUSE ITS ONLY USED TO EXPORT PDF.
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerView
            contentView
        }
        .padding(.bottom, .componentPadding)
        .padding(.horizontal, .componentPadding)
        .frame(maxWidth: .infinity)
        .background(Color.colorBackgroundGray)
        .cornerRadius(.cornerRadius)
    }

    // MARK: Private views
    private var headerView: some View {
        HStack(alignment: .center) {
            Text(String.ratings.uppercased())
                .font(.bold10)
                .lineLimit(1)
                .foregroundColor(.white)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .frame(height: .headerHeight)
    }

    private var contentView: some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(Color.colorBackgroundGrayLight)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)

            ratingsView()
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .center)
        .cornerRadius(.cornerRadius,
                      corners: [.bottomLeft, .bottomRight])
    }

    private func ratingsView() -> some View {
        VStack(spacing: 0) {
            let filteredRatings = ratings.filter { $0.key.isNotEmpty }
            ForEach(0..<filteredRatings.count, id: \.self) { rowIndex in
                if let rating = filteredRatings[safe: rowIndex] {
                    PDFStageInfoRatingView(
                        rating: rating,
                        rowIndex: rowIndex
                    )
                    .frame(height: 20)
                }
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let hPadding: CGFloat = 16
    static let vPadding: CGFloat = 4
    static let headerHeight: CGFloat = 20
    static let componentPadding: CGFloat = 2
}

struct PDFStageInfoRatingsView_Previews: PreviewProvider {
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
