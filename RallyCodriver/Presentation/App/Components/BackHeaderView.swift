// Copyright ©2023 Rally Innovation. All rights reserved.

import SwiftUI

struct BackHeaderView: View {
    // MARK: - Public properties
    var showAppLogo: Bool = true
    var showOKSOS: Bool = true
    var title: String? = nil
    var onBackPressed: (() -> Void)? = nil
    var onOKPressed: (() -> Void)? = nil
    var onSOSPressed: (() -> Void)? = nil

    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold20
            case iPadSizes.big.rawValue...:
                return .bold24
            default:
                return .bold20
        }
    }

    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading) {
            contentView
        }
        .padding(.vertical)
        .padding(.trailing)
        .frame(maxWidth: .infinity)
        .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeight),
               alignment: .center)
        .background(Color.colorTextTabbar.opacity(Double(.backgroundOpacity)))
    }

    // MARK: - Private views
    private var contentView: some View {
        ZStack {
            HStack(alignment: .center, spacing: 0) {
                BackButtonView(showLogo: false) {
                    onBackPressed?()
                }

                if showAppLogo {
                    Image.imageLogoColor
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding(.leading)
                }

                Spacer()
            }

            if !title.isEmptyOrNil {
                titleView
            }
            
            if showOKSOS {
                HStack(alignment: .center, spacing: 10) {
                    Spacer()
                    
                    OKButtonView() {
                        onOKPressed?()
                    }
                    
                    SOSButtonView() {
                        onSOSPressed?()
                    }
                }
            }
        }
        .padding(.vertical)
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .leading)
    }

    private var titleView: some View {
        VStack {
            if let title {
                Text(title.capitalized)
                    .font(titleFont)
                    .foregroundColor(.colorPrimary)
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .center)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 136
    static let backgroundOpacity: CGFloat = 0.15
    static let padding: CGFloat = 8
}

struct BackHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            HStack {
                BackHeaderView()
            }
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .top)
            .background(Color.white)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
