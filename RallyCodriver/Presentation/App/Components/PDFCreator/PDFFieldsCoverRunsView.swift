// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct PDFFieldsCoverRunsView: View {
    // MARK: - View objects
    var stageRunsData: [StageRunData]
    var distanceUnit: DistanceUnitType

    // USES FIXED SIZES BECOUSE ITS ONLY USED TO EXPORT PDF.
    var body: some View {
        VStack {
            headerView()

            ForEach(stageRunsData, id: \.id) { stageRun in
                stageRunView(stageRun)
            }
        }
        .frame(maxWidth: .infinity,
               alignment: .topLeading)
    }

    // MARK: Private views
    private func headerView() -> some View {
        HStack(alignment: .center) {
            header(title: .runTitle)
                .frame(width: .stageWidth)

            header(title: .start)
                .frame(width: .startWidth)

            header(title: .fieldCoverStageName, 
                   alignment: .leading)

            header(title: .lights)
                .frame(width: .lightsWidth)

            header(title: distanceUnit.rawValue)
                .frame(width: .distanceWidth)
        }
        .frame(height: .componentHeaderHeight)
        .frame(maxWidth: .infinity)
    }

    private func header(title: String, alignment: Alignment = .center) -> some View {
        VStack {
            Text(title.uppercased())
                .font(.regular10)
                .lineLimit(1)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity,
                       alignment: alignment)
                .padding(.vertical, .vPadding)
                .padding(.horizontal, alignment == .leading ? .hPadding : .vPadding)
        }
        .frame(height: .componentHeaderHeight)
        .background(Color.grayDarkest)
        .cornerRadius(.cornerRadius)
    }

    private func stageRunView(_ stageRun: StageRunData) -> some View {
        HStack(alignment: .center) {
            field(text: stageRun.num ?? "",
                  hint: "",
                  alignment: .center)
            .frame(width: .stageWidth)

            field(text: stageRun.time?.toFormattedShortTime ?? "",
                  hint: "",
                  alignment: .center)
            .frame(width: .startWidth)

            field(text: stageRun.name,
                  hint: "")

            lightsView(stageRun)
                .frame(width: .lightsWidth)

            field(text: stageRun.distance.formattedDistanceWithoutUnits,
                  hint: "",
                  alignment: .center)
            .frame(width: .distanceWidth)
        }
        .frame(maxWidth: .infinity,
               alignment: .leading)
    }

    private func field(text: String, hint: String, alignment: Alignment = .leading) -> some View {
        ZStack(alignment: .center) {
            Text(text)
                .multilineTextAlignment(alignment == .center ? .center : .leading)
                .font(.bold12)
                .foregroundColor(.colorTextTabbar)
                .frame(maxWidth: .infinity,
                       alignment: alignment)
                .padding(.horizontal, 4)
        }
        .frame(height: .componentFieldHeight)
        .background(
            RoundedRectangle(
                cornerSize: CGSize(width: 8,
                                   height: 8)
            )
            .fill(Color.white)
        )
    }

    private func lightsView(_ stageRun: StageRunData) -> some View {
        VStack(spacing: -12) {
            Image.iconLights
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(height: 24)
                .foregroundColor((stageRun.needLights ?? false) ? Color.white : Color.colorTextPrimary)

            Text(
                ((stageRun.needLights ?? false) ? String.on : String.off).uppercased()
            )
            .font(.bold12)
            .foregroundColor((stageRun.needLights ?? false) ? Color.white : Color.colorTextPrimary)
        }
        .padding(8)
        .frame(height: (stageRun.needLights ?? false) ? .componentFieldHeight - 2 : .componentFieldHeight)
        .background(
            RoundedRectangle(
                cornerSize: CGSize(width: 8,
                                   height: 8)
            )
            .fill((stageRun.needLights ?? false) ? Color.colorPrimary : Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: .cornerRadius)
                .stroke(Color.white, lineWidth: (stageRun.needLights ?? false) ? 2 : 0)
        )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeaderHeight: CGFloat = 20
    static let componentFieldHeight: CGFloat = 28
    static let stageWidth: CGFloat = 80
    static let startWidth: CGFloat = 80
    static let lightsWidth: CGFloat = 72
    static let distanceWidth: CGFloat = 88
    static let cornerRadius: CGFloat = 8
    static let hPadding: CGFloat = 16
    static let vPadding: CGFloat = 4
}

struct PDFFieldsCoverRunsView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            ZStack {
                Image.imageSplashBack
                    .resizable()
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
                    .edgesIgnoringSafeArea(.vertical)

                PDFFieldsCoverRunsView(
                    stageRunsData: stageRuns,
                    distanceUnit: .mile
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
