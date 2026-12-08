// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SettingsTemplateButton: View {
    // MARK: - Public properties
    var settings: SettingsData
    var isDefaultSettings: Bool = false
    var onSettingsPressed: ((_ settings: SettingsData) -> Void)?
    var onCopyPressed: ((_ settings: SettingsData) -> Void)?
    var onDeletePressed: ((_ settings: SettingsData) -> Void)?
    var onAddFavoritePressed: ((_ isFavorite: Bool, _ settings: SettingsData) -> Void)?
    
    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold20
            case iPadSizes.big.rawValue...:
                return .bold22
            default:
                return .bold20
        }
    }
    
    // MARK: - View body
    var body: some View {
        HStack(spacing: 0) {
            Text(settings.name)
                .font(titleFont)
                .foregroundColor(.colorTextTabbar)
                .lineLimit(1)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .leading)
                .padding(.leading)
                .padding(.horizontal)

            if !isDefaultSettings {
                Button(action: {
                    withAnimation {
                        onAddFavoritePressed?(!settings.isFavorite ,settings)
                    }
                }, label: {
                    Image(systemName: settings.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 30))
                        .foregroundColor(settings.isFavorite ? .red : .colorTextTabbar)
                })
                .padding(.horizontal)
                
                Button(action: {
                    onCopyPressed?(settings)
                }, label: {
                    Image.iconCopyTemplate
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.black)
                        .frame(height: .iconHeight)
                })
                .padding(.horizontal)

                Button(action: {
                    onDeletePressed?(settings)
                }, label: {
                    Image.iconNotesTrash
                        .resizable()
                        .scaledToFit()
                        .frame(height: .iconHeight)
                })
                .padding(.horizontal)
            }
        }
        .background(isDefaultSettings ? Color.grayLightest : Color.white)
        .cornerRadius(.cornerRadius)
        .shadow(color: .colorShadow, radius: .shadowRadius)
        .frame(height: fixedWindowSize.proportionalHeight(with: .heightSize),
               alignment: .center)
        .onTapGesture {
            onSettingsPressed?(settings)
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 112
    static let cornerRadius: CGFloat = 8
    static let shadowRadius: CGFloat = 4
    static let iconHeight: CGFloat = 30
}

struct SettingsTemplateButton_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .center, spacing: 40) {
                    SettingsTemplateButton(
                        settings: settingsData,
                        isDefaultSettings: false
                    )
                    
                    SettingsTemplateButton(
                        settings: settingsData,
                        isDefaultSettings: false
                    )

                    SettingsTemplateButton(
                        settings: settingsData,
                        isDefaultSettings: true
                    )
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
