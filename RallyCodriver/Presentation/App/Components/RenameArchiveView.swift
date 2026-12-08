// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct RenameArchiveView: View {
    // MARK: - View objects
    @Environment(\.popupIsPresented) private var popupIsPresented

    // MARK: - Private properties
    private var archive: any ArchiveProtocol
    private var onConfirm: ((any ArchiveProtocol, String) -> Void)?
    private var validation: String?
    @State private var archiveName: String
    @State private var fieldError: String? = nil
    @State private var isEnabled: Bool = true


    // MARK: - Initializers
    init(
        archive: any ArchiveProtocol,
        validation: String? = nil,
        onConfirm: ((any ArchiveProtocol, String) -> Void)? = nil
    ) {
        self.archive = archive
        self.validation = validation
        self.onConfirm = onConfirm
        _archiveName = State(initialValue: archive.nameWithoutExtension)
    }

    // MARK: - View Body
    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: .padding) {
                Text(String.rename)
                .font(.bold22)
                .foregroundColor(.colorTextTabbar)
                .padding(.top)
                .padding(.horizontal)

                TextFieldView(
                    text: $archiveName,
                    placeholder: String.modalArchiveRenameTitle,
                    fieldDescription: String.modalArchiveRenameField,
                    isFieldMandatory: true,
                    fieldError: fieldError, 
                    charactersLimit: Constants.charactersFolderLimit
                )
                .frame(maxWidth: .infinity)
                .padding(.horizontal, .padding * 2)
                .onChange(of: archiveName) { newValue in
                    guard newValue.isNotEmpty,
                          !newValue.validate(with: validation) else {
                        fieldError = nil
                        isEnabled = true
                        return
                    }
                    
                    fieldError = .fieldErrorInvalidFormat
                    isEnabled = false
                }

                VStack(alignment: .center) {
                    cellView(archive)
                        .frame(maxWidth: fixedWindowSize.proportionalWidth(with: .componentArchiveWidth))
                        .shadow(color: Color.colorShadow, radius: .cornerRadius)
                }
                .padding(.vertical, .padding)
                .padding(.horizontal)
                .frame(maxWidth: .infinity)
                .background(Color.colorBackgroundGrayLight)

                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: String.cancel)) {
                        popupIsPresented?.wrappedValue = false
                    }

                    ActionButton(data: .init(title: String.rename)) {
                        onConfirm?(archive, archiveName)
                        popupIsPresented?.wrappedValue = false
                    }
                    .disabled(!isEnabled)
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

    private func cellView(_ archive: (any ArchiveProtocol)?) -> some View {
        switch archive {
            case let folder as FolderData:
                return CellFolderView(folder: folder)
                    .asAnyView

            case let file as FileData:
                return CellFileView(file: file)
                    .asAnyView

            default:
                return EmptyView().asAnyView
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 40
    static let componentArchiveWidth: CGFloat = 416
}

// MARK: - View Previews
struct RenameArchiveView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack {
                    RenameArchiveView(
                        archive: FileData(
                            creationDate: .now,
                            modificationDate: .now,
                            name: "Shakedown",
                            url: .init(filePath: "2023/Shakedown.rc"),
                            type: .file,
                            fileType: .rc
                        ),
                        validation: nil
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
