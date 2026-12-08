// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct PDFFieldsCoverView: View {
    // MARK: - View objects
    var document: DocumentData

    var body: some View {
        ZStack(alignment: .topLeading) {
            Image.imageSplashBack
                .resizable()
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .edgesIgnoringSafeArea(.vertical)

            VStack(spacing: 0) {
                HStack {
                    Image.imageLogo
                        .resizable()
                        .padding(.bottom)
                        .scaledToFit()
                        .frame(height: 80)
                    Spacer()
                }
                .padding(.bottom)

                VStack {
                    HStack {
                        field(
                            text: document.stageData.year,
                            hint: .fieldCoverYear.uppercased()
                        )
                        .frame(width: 104)
                        
                        field(
                            text: document.stageData.championship,
                            hint: .fieldCoverChampionship.uppercased()
                        )

                        field(
                            text: document.stageData.rally,
                            hint: .fieldCoverRally.uppercased()
                        )
                        .frame(width: 312)
                    }
                    
                    HStack {
                        field(
                            text: document.stageData.name ?? "",
                            hint: .fieldCoverStageName.capitalized
                        )
                        
                        field(
                            text: document.stageData.distance?.formattedDistanceWithoutUnits ?? "",
                            hint: document.settingsData?.distanceUnitType.rawValue ?? .km
                        )
                        .frame(width: 104)
                    }
                    
                    HStack {
                        field(
                            text: document.stageData.driver ?? "",
                            hint: .fieldCoverDriver.capitalized
                        )

                        field(
                            text: document.stageData.car ?? "",
                            hint: .fieldCoverCar.capitalized
                        )
                        .frame(width: 240)
                    }
                }
                .padding(.bottom, 20)

                if let stageRuns = document.stageData.coverData?.stageRuns,
                   stageRuns.isNotEmpty {
                    PDFFieldsCoverRunsView(
                        stageRunsData: stageRuns,
                        distanceUnit: document.settingsData?.distanceUnitType ?? .km
                    )
                        .padding(.bottom, 20)
                }

                if let stageInfoData = document.stageData.stageInfo {
                    PDFStageInfoView(stageInfoData: stageInfoData)
                }
            }
            .padding()
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .topLeading)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
    }
    
    // MARK: Private views
    private func field(text: String, hint: String) -> some View {
        ZStack(alignment: .bottomTrailing) {
            Text(text)
                .multilineTextAlignment(.leading)
                .font(.bold12)
                .lineLimit(1)
                .foregroundColor(.colorPrimary)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .leading)
            
            Text(hint.lowercased())
                .font(.regular10)
                .foregroundColor(.colorTextPrimary)
                .padding(.horizontal, 4)
                .padding(.bottom, 2)
                .frame(maxHeight: .infinity,
                       alignment: .bottomTrailing)
        }
        .frame(height: 36)
        .background(
            RoundedRectangle(
                cornerSize: CGSize(width: 8,
                                   height: 8)
            ).fill(Color.white)
        )
    }
}

struct PDFFieldsCoverView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            PDFFieldsCoverView(
                document: document
            )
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
