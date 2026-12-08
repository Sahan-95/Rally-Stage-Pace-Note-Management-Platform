// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct OverwriteFileView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented
    
    // MARK: - Public properties
    var file: FileData? = nil
    var folder: FolderData? = nil
    var onConfirmDelete: ((_ file: FileData?, _ folder: FolderData?) -> Void)?
    
    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: .padding) {
                if (file != nil) {
                    Text(String.init(format: .documentsModalOverwriteFileTitle,
                                     file!.name))
                    .font(.bold22)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.top)
                    .padding(.horizontal)
                    
                    VStack(alignment: .center) {
                        CellFileView(file: file!)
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
                        
                        ActionButton(data: .init(title: String.overwrite)) {
                            onConfirmDelete?(file!, nil)
                            popupIsPresented?.wrappedValue = false
                        }
                    }
                }
                else {
                    Text(String.init(format: .documentsModalOverwriteFileTitle,
                                     folder!.name))
                    .font(.bold22)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.top)
                    .padding(.horizontal)
                    
                    VStack(alignment: .center) {
                        CellFolderView(folder: folder!)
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
                        
                        ActionButton(data: .init(title: String.overwrite)) {
                            onConfirmDelete?(nil, folder!)
                            popupIsPresented?.wrappedValue = false
                        }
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
struct OverwriteFileView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    OverwriteFileView(file: .init(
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
