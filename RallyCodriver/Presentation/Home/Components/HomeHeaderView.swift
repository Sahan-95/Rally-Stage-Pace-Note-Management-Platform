// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import Kingfisher

struct HomeHeaderView: View {
    // MARK: - Public properties
    var userLogo: URL?

    // MARK: - Private properties
    @StateObject private var imageLoader = ImageLoader()
    
    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading) {
            contentView

            Spacer()

            Color.colorPrimary
                .frame(height: fixedWindowSize.proportionalHeight(with: .colorHeight))
                .frame(maxWidth: .infinity)
        }
        .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeight))
        .onAppear {
            imageLoader.loadImage(from: userLogo)
        }
        .onChange(of: userLogo) { newValue in
            imageLoader.loadImage(from: newValue)
        }
    }

    // MARK: - Private views
    private var contentView: some View {
        HStack(alignment: .center) {
            Image.imageLogoColor
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: fixedWindowSize.proportionalHeight(with: .logoHeight))

            Spacer()

            if let userLogo {
                if let image = imageLoader.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: fixedWindowSize.proportionalHeight(with: .userHeight))
                }
            }
        }
        .padding(.top)
        .padding(.horizontal,
                 fixedWindowSize.proportionalWidth(with: .horizontalSpacing))
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 240
    static let logoHeight: CGFloat = 140
    static let userHeight: CGFloat = 120
    static let horizontalSpacing: CGFloat = 50
    static let colorHeight: CGFloat = 20
}

// MARK: - View previews
struct HomeHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    HomeHeaderView(
                        userLogo: URL(fileURLWithPath: "<>")
                    )
                    Spacer()
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
