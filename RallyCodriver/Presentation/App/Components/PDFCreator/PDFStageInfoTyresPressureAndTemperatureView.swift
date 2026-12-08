// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct PDFStageInfoTyresPressureAndTemperatureView: View {
    var title: String
    var tyresPressureAndTemperature: TyresPressureAndTemperatureViewData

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
            Text(title.uppercased())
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

            tyresElectionView
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .center)
        .cornerRadius(.cornerRadius,
                      corners: [.bottomLeft, .bottomRight])
    }

    private var tyresElectionView: some View {
        VStack {
            VStack(spacing: 0) {
                Text(String.tyresAv)
                    .font(.bold14)
                    .foregroundColor(.colorTextTabbar)

                HStack(spacing: 0) {
                    tyresTextField(text: tyresPressureAndTemperature.avLeft)

                    Rectangle()
                        .frame(height: 6)
                        .foregroundColor(.colorTextTabbar)

                    tyresTextField(text: tyresPressureAndTemperature.avRight)
                }

                Rectangle()
                    .frame(width: 6)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.vertical, -32)

                HStack(spacing: 0) {
                    tyresTextField(text: tyresPressureAndTemperature.arLeft)

                    Rectangle()
                        .frame(height: 6)
                        .foregroundColor(.colorTextTabbar)

                    tyresTextField(text: tyresPressureAndTemperature.arRight)
                }

                Text(String.tyresAr)
                    .font(.bold14)
                    .foregroundColor(.colorTextTabbar)
            }
            .padding(.vertical)
            .padding(.horizontal, 12)
        }
    }

    private func tyresTextField(text: String) -> some View {
        Text(text)
            .font(.bold12)
            .foregroundColor(.colorTextTabbar)
            .padding(4)
            .frame(minWidth: 80, minHeight: 60)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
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

struct PDFStageInfoTyresPressureAndTemperatureView_Previews: PreviewProvider {
    static var previews: some View {
        PDFStageInfoTyresPressureAndTemperatureView(
            title: "FIRST TYRES PRESSURES AND TEMPERATURES",
            tyresPressureAndTemperature: .init(election: 1,
                                               avLeft: "HARD",
                                               avRight: "HARD",
                                               arLeft: "HARD",
                                               arRight: "HARD")
        )
    }
}

