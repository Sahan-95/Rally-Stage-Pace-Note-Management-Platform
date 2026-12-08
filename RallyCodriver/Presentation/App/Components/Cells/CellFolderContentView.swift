// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct CellFolderContentView<Content: View, StyleType: ButtonStyle>: View {
    // MARK: - Public properties
    var folder: FolderData
    var isContextMenuAvailable: Bool = true
    var isSelected: Bool = false
    var contextMenuActions: [ArchiveMenuAction] = []
    var style: StyleType
    var contentView: () -> Content
    var onTapped: ((FolderData) -> Void)?
    var onMenuOptionTapped: ((ArchiveMenuAction, FolderData) -> Void)?

    // MARK: - View body
    var body: some View {
        Button(action: {
            dismissKeyboard()
            onTapped?(folder)
        }, label: {
            contentView()
        })
        .buttonStyle(style)
        .overlay {
            if isSelected && !(style is RallyFolderViewStyle) {
                RoundedRectangle(cornerRadius: .cornerRadius)
                    .stroke(Color.colorPrimary, style: .init(lineWidth: 2))
            }
        }
        .contextMenu {
            if isContextMenuAvailable {
                ForEach(contextMenuActions, id: \.self) { action in
                    actionMenu(action)
                }
            }
        }
    }

    // MARK: - Private views
    private func actionMenu(_ action: ArchiveMenuAction) -> some View {
        Button(action: {
            onMenuOptionTapped?(action, folder)
        }, label: {
            Text(action.title)
                .font(.medium16)
                .foregroundColor(action.color)
        })
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
}

// MARK: - View previews
struct CellFolderContentView_Previews: PreviewProvider {
    static let columns: [GridItem] = Array(repeating: .init(.flexible()), count: 4)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                ZStack {
                    Color.colorBackgroundGrayLight.ignoresSafeArea(.all)
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            CellFolderContentView(
                                folder: .init(
                                    creationDate: Date(),
                                    modificationDate: Date(),
                                    name: "2023",
                                    url: .init(filePath: "2023"),
                                    type: .folder),
                                isContextMenuAvailable: true,
                                style: YearFolderViewStyle(mainWindowSize: UIScreen.main.bounds.size)) {
                                    YearFolderView(folder: .init(
                                        creationDate: Date(),
                                        modificationDate: Date(),
                                        name: "2023",
                                        url: .init(filePath: "2023"),
                                        type: .folder))
                                }

                            CellFolderContentView(
                                folder: .init(
                                    creationDate: Date(),
                                    modificationDate: Date(),
                                    name: "WRC",
                                    url: .init(filePath: "2023/WRC"),
                                    type: .folder),
                                isContextMenuAvailable: true,
                                isSelected: true,
                                style: ChampionshipFolderViewStyle(mainWindowSize: UIScreen.main.bounds.size)) {
                                    ChampionshipFolderView(folder: .init(
                                        creationDate: Date(),
                                        modificationDate: Date(),
                                        name: "WRC",
                                        url: .init(filePath: "2023/WRC"),
                                        type: .folder))
                                }

                            CellFolderContentView(
                                folder: .init(
                                    creationDate: Date(),
                                    modificationDate: Date(),
                                    name: "CANADA",
                                    url: .init(filePath: "2023/WRC/CANADA"),
                                    type: .folder),
                                isContextMenuAvailable: true,
                                isSelected: true,
                                style: RallyFolderViewStyle(mainWindowSize: UIScreen.main.bounds.size)) {
                                    RallyFolderView(folder:.init(
                                        creationDate: Date(),
                                        modificationDate: Date(),
                                        name: "CANADA",
                                        url: .init(filePath: "2023/WRC/CANADA"),
                                        type: .folder))
                                }
                        }
                    }
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
