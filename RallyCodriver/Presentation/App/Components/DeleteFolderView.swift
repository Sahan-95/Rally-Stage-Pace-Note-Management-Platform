// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct DeleteFolderView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    // MARK: - Public properties
    var folder: FolderData
    var onConfirmDelete: ((FolderData) -> Void)?

    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: .padding) {
                Text(String.init(format: .documentsModalDeleteFolderTitle,
                                 folder.name))
                .font(.bold22)
                .foregroundColor(.colorTextTabbar)
                .padding(.top)
                .padding(.horizontal)

                VStack(alignment: .center) {
                    CellFolderView(folder: folder)
                    .frame(maxWidth: fixedWindowSize.proportionalWidth(with: .componentFolderWidth))
                    .shadow(color: Color.colorShadow, radius: .cornerRadius)

                }
                .padding(.vertical, .padding)
                .padding(.horizontal)
                .frame(maxWidth: fixedWindowSize.width / 2)
                .background(Color.colorBackgroundGrayLight)

                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: String.cancel)) {
                        popupIsPresented?.wrappedValue = false
                    }

                    ActionButton(data: .init(title: String.delete)) {
                        onConfirmDelete?(folder)
                        popupIsPresented?.wrappedValue = false
                    }
                }
            }
            .padding(.vertical)
            .background(Color.white)
            .cornerRadius(.cornerRadius)
            .shadow(color: Color.colorShadow, radius: .cornerRadius)

            Spacer()
        }
        .padding(.horizontal)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentFolderWidth: CGFloat = 424
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 40
}

// MARK: - View Previews
struct DeleteFolderView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    DeleteFolderView(folder: .init(
                        creationDate: Date(),
                        modificationDate: Date(),
                        name: "Montecarlo",
                        url: .init(filePath: "Montecarlo"),
                        type: .folder)
                    )
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .center)
            }
            .background(Color.colorBackgroundGrayLight.opacity(0.85))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
