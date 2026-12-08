// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct PDFNotesHeaderView: View {
    // MARK: - Public properties
    var currentStage: String
    var name: String
    var description: String

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.grayMediumDark
            HStack(alignment: .center, spacing: 0) {
                AppLogoView()
                Spacer()
                StageTitlePageView(currentStage: currentStage,
                                   name: name,
                                   description: .constant(description))
                .frame(maxWidth: 320)
            }
            .padding()
            .frame(maxWidth: .infinity,
                   alignment: .leading)
        }
        .frame(maxWidth: .infinity,
               alignment: .top)
    }
}

struct PDFNotesHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            PDFNotesHeaderView(
                currentStage: "1/10/19",
                name: "Serras de Fafe e Felgueiras",
                description: "12.423"
            )
            .frame(
                width: Constants.pdfImageRect.width,
                height: 80,
                alignment: .top
            )
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
