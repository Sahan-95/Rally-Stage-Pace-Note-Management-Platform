// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct ActiveDocumentsView: View {
    // MARK: - Public properties
    var items: [ActiveDocumentViewData]?
    var actionRemove: ((URL) -> Void)? = nil
    var actionClicked: ((URL, FileType) -> Void)? = nil
    var actionRemoveAll: (() -> Void)? = nil

    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(String.titleActiveDocuments)
                    .font(.bold16)
                    .foregroundColor(.white)
                    .padding(.titlePadding)

                Spacer()

                if items?.isNotEmpty == true {
                    Button(action: {
                        actionRemoveAll?()
                    }) {
                        HStack {
                            Text(String.deleteActiveDocuments.uppercased())
                                .font(.bold14)
                                .foregroundColor(.white)
                            Image.iconNotesTrash
                                .resizable()
                                .renderingMode(.template)
                                .foregroundColor(.white)
                                .scaledToFit()
                                .frame(maxHeight: .iconHeightSize)
                        }
                        .padding(.titlePadding)
                    }
                }
            }

            contentView
        }
        .padding(.bottom, .componentPadding)
        .padding(.horizontal, .componentPadding)
        .background(Color.colorBackgroundGray)
        .cornerRadius(.cornerRadius)
    }

    // MARK: - Private views
    private var contentView: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let items {
                ScrollView(showsIndicators: false) {
                    ForEach(Array(zip(items.indices, items)), id: \.0) { index, item in
                        CellActiveDocumentView(data: item) {
                            actionClicked?(item.url, item.typle ?? FileType.pdf)
                        } actionRemove: { url in
                            actionRemove?(url)
                        }

                        Divider()
                    }
                    .padding(.vertical, .titlePadding)
                }
                .scrollBounceBehavior(.basedOnSize)
            } else {
                // Empty case view
                Rectangle()
                    .fill(Color.white)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: fixedWindowSize.proportionalHeight(with: .heightSize),
               alignment: .topLeading)
        .background(Color.white)
        .cornerRadius(.cornerRadius)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 460
    static let iconHeightSize: CGFloat = 20
    static let cellHorizontalPadding: CGFloat = 8
    static let componentPadding: CGFloat = 2
    static let titlePadding: CGFloat = 8
    static let itemsSpacing: CGFloat = 0
    static let cornerRadius: CGFloat = 8
}

// MARK: - View Previews
struct ActiveDocumentsView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(spacing: 100) {
                    ActiveDocumentsView(items: [
                        ActiveDocumentViewData(id: UUID(),
                                               url: URL( filePath: ""),
                                               title: "SS. 2/6 SANTA QUITERIA - 23.250 km | R.FAFE LA GELGUEIRA - "),
                        ActiveDocumentViewData(id: UUID(),
                                               url: URL( filePath: ""),
                                               title: "SS. 2/6 SANTA QUITERIA - 23.250 km | R.FAFE LA GELGUEIRA - "),
                        ActiveDocumentViewData(id: UUID(),
                                               url: URL( filePath: ""),
                                               title: "SS. 2/6 SANTA QUITERIA - 23.250 km | R.FAFE LA GELGUEIRA - "),
                        ActiveDocumentViewData(id: UUID(),
                                               url: URL( filePath: ""),
                                               title: "SS. 2/6 SANTA QUITERIA - 23.250 km | R.FAFE LA GELGUEIRA - ")
                    ], actionRemove:{_ in
                        
                    })

                    ActiveDocumentsView()
                }
                .frame(maxHeight: .infinity,
                       alignment: .top)
                .padding(20)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
