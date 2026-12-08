// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct CellFolderViewStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var mainWindowSize: CGSize
    
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .frame(height: mainWindowSize.proportionalHeight(with: .heightSize),
                   alignment: .leading)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: .cornerRadius)
                    .stroke(Color.colorTextPrimary,
                            lineWidth: 1
                           )
            )
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

struct CellFolderView: View {
    // MARK: - Public properties
    var folder: FolderData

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
        HStack(alignment: .center, spacing: .spacing) {
            Image.iconDocumentsFolder
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeightSize))

            Text(folder.name)
                .font(.bold16)
                .lineLimit(2)
                .foregroundColor(.colorTextPrimary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
        }
        .padding(.horizontal, .spacing)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeightSize: CGFloat = 56
    static let heightSize: CGFloat = 128
    static let itemsPadding: CGFloat = 14
    static let titlePadding: CGFloat = 16
    static let cornerRadius: CGFloat = 8
    static let spacing: CGFloat = 8
}

// MARK: - View previews
struct CellFolderView_Previews: PreviewProvider {
    static let columns: [GridItem] = Array(repeating: .init(.flexible()), count: 4)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                ZStack {
                    Color.colorBackgroundGrayLight.ignoresSafeArea(.all)
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            CellFolderView(
                                folder: .init(
                                    creationDate: Date(),
                                    modificationDate: Date(),
                                    name: "Pacenotes",
                                    url: .init(filePath: "2022"),
                                    type: .folder)
                            )

                            CellFolderView(
                                folder: .init(
                                    creationDate: Date(),
                                    modificationDate: Date(),
                                    name: "Notebook",
                                    url: .init(filePath: "2023"),
                                    type: .folder)
                            )
                        }
                    }
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
