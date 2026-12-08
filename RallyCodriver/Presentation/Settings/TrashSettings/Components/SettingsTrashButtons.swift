// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct SettingsTrashButtons: View {
    // MARK: - Public properties
    var archive:  TrashArchive
    var onRestorePressed: ((_ archive: TrashArchive) -> Void)?
    var onDeletePressed: ((_ archive: TrashArchive) -> Void)?

    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                .bold20
            case iPadSizes.big.rawValue...:
                .bold22
            default:
                .bold20
        }
    }

    private var subtitleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                .regular12
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                .regular14
            case iPadSizes.big.rawValue...:
                .regular16
            default:
                .regular14
        }
    }

    // MARK: - View body
    var body: some View {
        HStack(spacing: .spacing) {
            archive.icon
                .resizable()
                .scaledToFit()
                .frame(width: .iconTypeSize,
                       height: fixedWindowSize.proportionalHeight(with: .heightSize))

            titlesView

            Spacer()

            Button(action: {
                onRestorePressed?(archive)
            }, label: {
                Image.iconRestoreArchive
                    .resizable()
                    .scaledToFit()
                    .frame(width: .iconSize)
            })
            .padding(.trailing)

            Button(action: {
                onDeletePressed?(archive)
            }, label: {
                Image.iconNotesTrash
                    .resizable()
                    .scaledToFit()
                    .frame(width: .iconSize)
            })
        }
        .padding()
        .background(Color.white)
        .cornerRadius(.cornerRadius)
        .shadow(color: .colorShadow, radius: .shadowRadius)
        .frame(height: fixedWindowSize.proportionalHeight(with: .heightSize),
               alignment: .center)
        .padding(.bottom)
    }

    private var titlesView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(archive.trashName)
                .font(titleFont)
                .foregroundColor(.colorTextTabbar)
                .lineLimit(1)

            Text(archive.originalStackURL)
                .font(subtitleFont)
                .foregroundColor(.colorTextTabbar)
                .lineLimit(2)

            Text(String(format: .archiveDeleteOn,
                        String.deleted.capitalized,
                        "\(archive.dateDeleted)"))
                .font(subtitleFont)
                .foregroundColor(.colorRed)
                .lineLimit(1)
        }
        .frame(alignment: .leading)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 112
    static let spacing: CGFloat = 16
    static let cornerRadius: CGFloat = 8
    static let shadowRadius: CGFloat = 4
    static let iconSize: CGFloat = 24
    static let iconTypeSize: CGFloat = 48
}

struct SettingsTrashButtons_Previews: PreviewProvider {
    static var previews: some View {
        VStack(alignment: .center, spacing: 120) {
            SettingsTrashButtons(
                archive: folderTrash
            )

            SettingsTrashButtons(
                archive: fileTrash
            )
        }
    }
}
