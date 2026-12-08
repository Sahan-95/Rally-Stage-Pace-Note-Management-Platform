// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct NoteSettingsHeaderView: View {
    // MARK: - View objects
    @ObservedObject var state: SettingsState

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
                return .regular16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .regular18
            case iPadSizes.big.rawValue...:
                return .regular22
            default:
                return .regular18
        }
    }

    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading) {
            contentView
        }
        .padding(.vertical)
        //.padding(.trailing)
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
                    state.onBackPressed()
                }

                ActionButton(
                    data: .init(title: String.saveSettings.uppercased())) {
                        state.onSaveSettingsPressed()
                    }
                    .disabled(!state.isSaveSettingsEnable)
                    .padding(.leading)

                Spacer()

                if state.isRestoreSettingsAvailable {
                    ActionButton(data: ActionButtonData(title: String.restoreDefault.uppercased())) {
                        state.onRestoreSettingsPressed()
                    }
                    .padding(.trailing, 8)
                }
                
                if state.isSaveTemplateSettingsAvailable {
                    ActionButton(data: ActionButtonData(title: String.saveTemplateSettings.uppercased())) {
                        state.showTemplateNameTextView.toggle()
                    }
                    .padding(.trailing, 8)
                }
            }
            .padding(.vertical)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .leading)

            titleView
                .frame(maxWidth: .infinity,
                       alignment: .center)
        }
    }

    private var titleView: some View {
        VStack {
            if !state.isSaveTemplateSettingsAvailable {
                Text(state.settingsHeaderTitle)
                    .font(titleFont)
                    .foregroundColor(.colorTextPrimary)

                Text(state.settingsHeaderDescription)
                    .font(subtitleFont)
                    .foregroundColor(.colorPrimary)
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 136
    static let backgroundOpacity: CGFloat = 0.15
}

struct NoteSettingsHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            HStack {
                NoteSettingsHeaderView(state: .init(settingsType: .fromGlobal))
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
