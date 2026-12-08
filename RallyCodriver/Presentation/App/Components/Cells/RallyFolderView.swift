// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct RallyFolderViewStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var mainWindowSize: CGSize
    
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .frame(height: mainWindowSize.proportionalHeight(with: .heightSize),
                   alignment: .leading)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

struct RallyFolderView: View {
    // MARK: - Public properties
    var folder: FolderData
    var isSelected: Bool = false
    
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

    // MARK: - View body
    var body: some View {
        Image.imageRallyStickerEmpty
            .resizable()
            .renderingMode(isSelected ? .template : .original)
            .foregroundColor(isSelected ? .colorPrimary : .white)
            .aspectRatio(contentMode: .fit)
            .frame(maxHeight: .infinity)
            .overlay {
                rallyTitleView
            }
    }
    
    private var rallyTitleView: some View {
        Text(folder.name.uppercased())
            .font(titleFont)
            .foregroundColor(isSelected ? .white : .colorPrimary)
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.8)
            .padding(.top, .titlePadding)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 134
    static let itemsPadding: CGFloat = 14
    static let titlePadding: CGFloat = 16
}

// MARK: - View previews
struct RallyFolderView_Previews: PreviewProvider {
    static let columns: [GridItem] = Array(repeating: .init(.flexible()), count: 4)
    
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                ZStack {
                    Color.colorBackgroundGrayLight.ignoresSafeArea(.all)
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            RallyFolderView(folder: FolderData(
                                creationDate: Date(),
                                modificationDate: Date(),
                                name: "MONTECARLO",
                                url: .init(filePath: "2023/WRC/MONTECARLO"),
                                type: .folder)
                            )
                            
                            RallyFolderView(
                                folder: FolderData(
                                    creationDate: Date(),
                                    modificationDate: Date(),
                                    name: "CANADA",
                                    url: .init(filePath: "2023/WRC/CANADA"),
                                    type: .folder),
                                isSelected: true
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
