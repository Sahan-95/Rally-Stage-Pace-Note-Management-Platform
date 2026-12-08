// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View style
struct CellFileViewStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var mainWindowSize: CGSize
    
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .frame(height: mainWindowSize.proportionalHeight(with: .heightSize),
                   alignment: .leading)
            .background(Color.white)
            .cornerRadius(8)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

struct CellFileView: View {
    @EnvironmentObject private var cloudManager: CloudManager
    
    @Injected private var activeFileUseCaseProtocol: ActiveFileUseCaseProtocol

    // MARK: - Public properties
    var file: FileData
    var isContextMenuAvailable: Bool = true
    var isSelected: Bool = false
    var onTapped: ((FileData) -> Void)?
    var onMenuOptionTapped: ((ArchiveMenuAction, FileData) -> Void)?

    // MARK: - Private properties
    @State private var shareUrl: URL?
    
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

    private var iconFile: Image {
        file.fileType.icon
    }
    
    
    // MARK: - View body
    var body: some View {
        Button(action: {
            dismissKeyboard()
            onTapped?(file)
        }, label: {
            contentView
        })
        .buttonStyle(CellFileViewStyle(mainWindowSize: fixedWindowSize))
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: .cornerRadius)
                    .stroke(Color.colorPrimary, style: .init(lineWidth: 2))
            }
        }
        .contextMenu {
            if isContextMenuAvailable {
                ForEach(menuActions(for: file), id: \.self) { action in
                    if action == .share {
                        if let shareUrl = shareUrl {
                            ShareLink(item: shareUrl)
                        } else {
                            ProgressView("Loading...")
                                .onAppear {
                                    loadShareUrl(fileUrl: file.url)
                                }
                        }
                    } else {
                        Button(action: {
                            onMenuOptionTapped?(action, file)
                        }, label: {
                            Text(action.title)
                                .font(.medium16)
                                .foregroundColor(action.color)
                        })
                    }
                }
            }
        }
    }

    // MARK: - Private views
    private var contentView: some View {
        HStack(alignment: .center, spacing: .spacing) {
            iconFile
                .resizable()
                .aspectRatio(contentMode: .fit)

            VStack(alignment: .leading, spacing: .smallSpacing) {
                if ((file.stageNum) != nil) {
                    Text(file.stageNum ?? "")
                        .font(.bold14)
                        .foregroundColor(.colorTextPrimary)
                }
                Text("\(file.nameWithoutExtension)")
                    .font(.bold14)
                    .foregroundColor(.colorTextPrimary)
                if let modificationDate = file.modificationDate?.formattedLongDate {
                    Text(modificationDate)
                        .font(.regular12)
                        .foregroundColor(.colorTextPrimary)
                }
            }
            .frame(maxWidth: .infinity,
                   alignment: .leading)
        }
        .padding(.spacing)
    }

    private func menuActions(for file: FileData) -> [ArchiveMenuAction] {
        let result = activeFileUseCaseProtocol.existActiveDocument(file.url)
        switch result {
            case .success(_):
                return ArchiveMenuAction.allFilesActionsActiveDocumnet

            case .failure(_):
                return ArchiveMenuAction.allFilesActions
        }
    }
    
    private func loadShareUrl(fileUrl: URL) {
        Task {
            do {
                let url = try await cloudManager.absoluteCloudPath(fileUrl)
                DispatchQueue.main.async {
                    self.shareUrl = url
                }
            } catch {
                print("Failed to load file: \(error)")
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 128
    static let itemsPadding: CGFloat = 14
    static let titlePadding: CGFloat = 16
    static let cornerRadius: CGFloat = 8
    static let spacing: CGFloat = 8
    static let smallSpacing: CGFloat = 4
}

// MARK: - View previews
struct CellFileView_Previews: PreviewProvider {
    static let columns: [GridItem] = Array(repeating: .init(.flexible()), count: 4)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                ZStack {
                    Color.colorBackgroundGrayLight.ignoresSafeArea(.all)
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            CellFileView(file: .init(
                                creationDate: Date(),
                                modificationDate: Date(),
                                name: "SS1",
                                url: .init(filePath: "2023/SS1.rc"),
                                type: .folder,
                                fileType: .rc)
                            )

                            CellFileView(file: .init(
                                creationDate: Date(),
                                modificationDate: Date(),
                                name: "Roadbook",
                                url: .init(filePath: "2023/roadbook.pdf"),
                                type: .folder,
                                fileType: .pdf)
                            )

                            CellFileView(
                                file: .init(
                                    creationDate: Date(),
                                    modificationDate: Date(),
                                    name: "Voice",
                                    url: .init(filePath: "2023/voice.mp3"),
                                    type: .folder,
                                    fileType: .mp3
                                ),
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
