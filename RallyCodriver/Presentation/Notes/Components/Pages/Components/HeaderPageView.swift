// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct HeaderPageView: View {
    // MARK: - Public properties
    var mode: NoteModeType = .N
    var onBackPressed: (() -> ())? = nil
    var onUndo: (() -> ())? = nil
    var onRedo: (() -> ())? = nil
    @Binding var isSelecting: Bool
    @Binding var isFixing: Bool
    @Binding var showGridSelection: Bool
    @Binding var showUndoRedo: Bool
    @Binding var isRedoEnabled: Bool
    @Binding var isUndoEnabled: Bool
    @Binding var showImportPages: Bool
    @Binding var showImportImages: Bool
    @Binding var showZoomIn: Bool
    @Binding var showZoomOut: Bool
    var isDocumentPortrait: Bool
    @Binding var showImportPagesOrientationAlert: Bool
    @Binding var showImportImagesOrientationAlert: Bool
    @Binding var showZoomOrientationAlert: Bool
    @Binding var showFixConfirmation: Bool
    
    
    // MARK: - View body
    var body: some View {
        ZStack {
            Color.grayMediumDark
            VStack(spacing: 0) {
                HStack() {
                    if !isFixing {
                        BackButtonView(onBackPressed: onBackPressed)
                            .padding(.trailing)
                    }
                    Group {
                        if isFixing {
                            Spacer()
                        }
                        ActionButton(
                            data: .init(
                                icon: Image(systemName: .gridIcon)
                            ),
                            action: {
                                showGridSelection.toggle()
                            }
                        )
                        .padding(.trailing)
                        if !isSelecting {
                            if !isFixing {
                                ActionButton(
                                    data: .init(
                                        icon: Image(systemName: .importIcon)
                                    ),
                                    action: {
                                        if isDocumentPortrait {
                                            showImportPages.toggle()
                                        }
                                        else {
                                            showImportPagesOrientationAlert.toggle()
                                        }
                                    }
                                )
                                //.padding(.trailing)
                                ActionButton(
                                    data: .init(
                                        icon: Image(systemName: .importImageIcon)
                                    ),
                                    action: {
                                        if isDocumentPortrait {
                                            showImportImages.toggle()
                                        }
                                        else {
                                            showImportImagesOrientationAlert.toggle()
                                        }
                                    }
                                )
                                .padding(.trailing)
                                ActionButton(
                                    data: .init(
                                        icon: Image(systemName: .fixFillIcon)
                                    ),
                                    action: {
                                        showFixConfirmation = true
                                    }
                                )
                            }
                            else {
                                Spacer()
                                ActionButton(
                                    data: .init(
                                        icon: Image(systemName: .zoomInIcon)
                                    ),
                                    action: {
                                        if isDocumentPortrait {
                                            showZoomIn.toggle()
                                        }
                                        else {
                                            showZoomOrientationAlert.toggle()
                                        }
                                    }
                                )
                                .padding(.trailing)
                                ActionButton(
                                    data: .init(
                                        icon: .iconNotesPages
                                    ),
                                    action: {
                                        withAnimation {
                                            isFixing.toggle()
                                        }
                                    }
                                )
                                .padding(.trailing)
                                ActionButton(
                                    data: .init(
                                        icon: Image(systemName: .zoomOutIcon)
                                    ),
                                    action: {
                                        if isDocumentPortrait {
                                            showZoomOut.toggle()
                                        }
                                        else {
                                            showZoomOrientationAlert.toggle()
                                        }
                                    }
                                )
                                Spacer()
                            }
                        }
                    }
                    Spacer()
                    if !isFixing {
                        if showUndoRedo {
                            ActionButton(
                                data: .init(
                                    icon: .iconNotesUndo,
                                    squared: true
                                ),
                                action: onUndo ?? {}
                            )
                            .disabled(!isUndoEnabled)
                            .opacity(isUndoEnabled ? 1 : 0.7)
                            
                            ActionButton(
                                data: .init(
                                    icon: .iconNotesRedo,
                                    squared: true
                                ),
                                action: onRedo ?? {}
                            )
                            .disabled(!isRedoEnabled)
                            .opacity(isRedoEnabled ? 1 : 0.7)
                        }
                        ActionButton(
                            data: .init(
                                title: isSelecting ? .done.uppercased() : .select.uppercased()
                            ),
                            action: {
                                withAnimation {
                                    isSelecting.toggle()
                                }
                            }
                        )
                        .padding(.trailing)
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
        }
        .background(mode.color)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let headerLineHeight: CGFloat = 16
    static let selectButtonWidth: CGFloat = 200
    static let addButtonWidth: CGFloat = 150
}

// MARK: - Private extension String
private extension String {
    static let gridIcon: String = "rectangle.grid.3x2"
    static let importIcon: String = "doc.badge.plus"
    static let importImageIcon: String = "photo.badge.plus"
    static var fixIcon: String = "textformat.size"
    static var fixFillIcon: String = "textformat.size"
    static var zoomInIcon: String = "minus.magnifyingglass"
    static var zoomOutIcon: String = "plus.magnifyingglass"
}

struct HeaderPageView_Previews: PreviewProvider {
    @State private static var imageToImport: URL?
    
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                HeaderPageView(
                    isSelecting: .constant(false),
                    isFixing: .constant(false),
                    showGridSelection: .constant(false),
                    showUndoRedo: .constant(true),
                    isRedoEnabled: .constant(false),
                    isUndoEnabled: .constant(false),
                    showImportPages: .constant(true),
                    showImportImages: .constant(true),
                    showZoomIn: .constant(true),
                    showZoomOut: .constant(true),
                    isDocumentPortrait: true,
                    showImportPagesOrientationAlert: .constant(false),
                    showImportImagesOrientationAlert: .constant(false),
                    showZoomOrientationAlert: .constant(false),
                    showFixConfirmation: .constant(false)
                )
                .frame(height: proxy.size.proportionalHeight(with: 176))
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
