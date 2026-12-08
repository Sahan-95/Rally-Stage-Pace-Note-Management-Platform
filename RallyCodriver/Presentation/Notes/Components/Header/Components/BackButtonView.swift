// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct BackButtonView: View {
    // MARK: - Public properties
    var showLogo: Bool = true
    var onBackPressed: (() -> ())? = nil
    
    // MARK: - View body
    var body: some View {
        HStack(alignment: .center) {
            backButton
            if showLogo {
                AppLogoView()
                    .padding(.trailing, .trailingPadding)
            }
        }
    }
    
    private var backButton: some View {
        HStack(alignment: .center) {
                   Button {
                       onBackPressed?()
                   } label: {
                       VStack {
                           Image.iconBack
                               .resizable()
                               .frame(
                                   width: fixedWindowSize.proportionalWidth(with: .iconWidth),
                                   height: fixedWindowSize.proportionalHeight(with: .iconHeight)
                               )
                               .padding([.vertical, .trailing], .padding)
                               .padding(.leading, .backLeadingPadding)
                       }
                       .frame(maxWidth: .infinity,
                              maxHeight: .infinity)
                   }
               }
               .padding(.padding)
               .frame(
                   width: fixedWindowSize.proportionalWidth(with: .backContainerWidth),
                   height: fixedWindowSize.proportionalHeight(with: .backContainerHeight)
               )
               .background(Color.grayDarkest)
               .cornerRadius(.cornerRadius, corners: [.bottomRight, .topRight])
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let backContainerWidth: CGFloat = 95
    static let backContainerHeight: CGFloat = 155
    static let iconWidth: CGFloat = 36
    static let iconHeight: CGFloat = 36
    static let logoWidth: CGFloat = 208
    static let logoHeight: CGFloat = 88
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 16
    static let trailingPadding: CGFloat = 4
    static let backLeadingPadding: CGFloat = 32
}

struct BackButtonView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                BackButtonView()
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
