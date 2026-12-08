// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct DeleteFileView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented
    
    // MARK: - Public properties
    var file: FileData
    var onConfirmDelete: ((FileData) -> Void)?
    
    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: .padding) {
                Text(String.init(format: .documentsModalDeleteFileTitle,
                                 file.name))
                .font(.bold22)
                .foregroundColor(.colorTextTabbar)
                .padding(.top)
                .padding(.horizontal)
                
                VStack(alignment: .center) {
                    CellFileView(file: file)
                    .frame(maxWidth: fixedWindowSize.proportionalWidth(with: .componentFileWidth))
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
                        onConfirmDelete?(file)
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
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 40
    static let componentFileWidth: CGFloat = 424
}

// MARK: - View Previews
struct DeleteFileView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    DeleteFileView(file: .init(
                        creationDate: Date(),
                        modificationDate: Date(),
                        name: "Shakedown",
                        url: .init(filePath: "2023/Shakedown.rc"),
                        type: .file,
                        fileType: .rc)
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
