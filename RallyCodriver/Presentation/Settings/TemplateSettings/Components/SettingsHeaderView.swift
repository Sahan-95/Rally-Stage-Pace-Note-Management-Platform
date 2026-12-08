// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SettingsHeaderView: View {
    // MARK: - Public properties
    var headerTitle: GlobalSettingsSelected
    var onBackPressed: (() -> Void)? = nil
    
    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold18
            case iPadSizes.big.rawValue...:
                return .bold22
            default:
                return .bold18
        }
    }
    
    private var subtitleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .regular18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .regular20
            case iPadSizes.big.rawValue...:
                return .regular24
            default:
                return .regular20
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
        HStack(alignment: .center, spacing: 0) {
            BackButtonView(showLogo: false) {
                onBackPressed?()
            }
            
            Spacer()
            
            titleView
            
            Spacer()
        }
        .padding(.vertical)
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .leading)
    }
    
    private var titleView: some View {
        VStack {
            Text(String.globalSettings.capitalized)
                .font(titleFont)
                .foregroundColor(.colorTextPrimary)
            Text(descriptionTitle.uppercased())
                .font(subtitleFont)
                .foregroundColor(.colorPrimary)
        }
    }

    var descriptionTitle: String {
        switch headerTitle {
            case .codriverApp:
                return String.settingsApp
            case .profile:
                return String.settingsCodriverProfile
            case .settingsTemplates:
                return String.settingsNotebooks
            case .trash:
                return String.settingsTrash
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 136
    static let backgroundOpacity: CGFloat = 0.15
}

struct SettingsHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            HStack {
                SettingsHeaderView(headerTitle: .codriverApp)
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
