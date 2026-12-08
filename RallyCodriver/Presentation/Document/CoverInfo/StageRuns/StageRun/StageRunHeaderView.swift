// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct StageRunHeaderView: View {
    var distanceUnitType: DistanceUnitType

    // MARK: - View body
    var body: some View {
        HStack(alignment: .center) {
            Spacer()
                .frame(width: fixedWindowSize.proportionalWidth(with: .leadingSpaceWidth))
                .padding(.trailing, 2)

            header(title: .runTitle)
                .frame(width: fixedWindowSize.proportionalWidth(with: .stageWidth))

            header(title: .startTitle)
                .frame(width: fixedWindowSize.proportionalWidth(with: .startWidth))

            header(title: .fieldCoverStageName, 
                   alignment: .center)

            header(title: .lights)
                .frame(width: fixedWindowSize.proportionalWidth(with: .lightsWidth))

            header(title: distanceUnitType.rawValue)
                .frame(width: fixedWindowSize.proportionalWidth(with: .distanceWidth))

            Spacer()
                .frame(width: fixedWindowSize.proportionalWidth(with: .trailingSpaceWidth))
                .padding(.leading, 2)
        }
        .padding(.horizontal)
        .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeight))
        .frame(maxWidth: .infinity)
    }

    private func header(title: String, alignment: Alignment = .center) -> some View {
        VStack {
            Text(title.uppercased())
                .font(.regular14)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity,
                       alignment: alignment)
                .padding(.vertical, .vPadding)
                .padding(.horizontal, alignment == .leading ? .hPadding : .vPadding)
        }
        .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeight))
        .background(Color.grayDarkest)
        .cornerRadius(.cornerRadius)
        .asAnyView
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 52
    static let leadingSpaceWidth: CGFloat = 80
    static let trailingSpaceWidth: CGFloat = 88
    static let stageWidth: CGFloat = 160
    static let startWidth: CGFloat = 220
    static let lightsWidth: CGFloat = 160
    static let distanceWidth: CGFloat = 240
    static let cornerRadius: CGFloat = 8
    static let hPadding: CGFloat = 16
    static let vPadding: CGFloat = 4
}

// MARK: - View previews
struct StageRunHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    StageRunHeaderView(distanceUnitType: .km)
                    Spacer()
                }
                .padding(.top)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
