// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

enum PopupType {
    case folderCreate
    case folderYearCreate
    case folderRename(folder: FolderData)
    case folderCopy(folder: FolderData)
    case folderMove(folder: FolderData)
    case folderDelete(folder: FolderData)
    case folderToActiveDocument(folder: FolderData)
    case fileRename(file: FileData, validation: String?)
    case fileCopy(file: FileData)
    case fileMove(file: FileData)
    case fileDelete(file: FileData)
    case filesImport(rootFolder: URL?, filesURLs: [URL])
    case selectStarTime
    case selectSettingsTemplate
    case saveOrContinue
    case exportToPDF(document: DocumentData)
    case selectRallyOnAction(rallyURL: URL?)
    case selectSplitsFromDocument
    case removeAllActiveDocuments
    case removeTrashArchive(archive: TrashArchive)
    case removeTrash
}

struct Popup<T: View>: ViewModifier {
    let popup: T
    let alignment: Alignment
    let direction: Direction
    var isPresented: Binding<Bool>

    init(isPresented: Binding<Bool>,
         alignment: Alignment,
         direction: Direction,
         @ViewBuilder content: () -> T) {
        self.isPresented = isPresented
        self.alignment = alignment
        self.direction = direction
        popup = content()
    }

    func body(content: Content) -> some View {
        ZStack {
            content
                .fullScreenCover(isPresented: isPresented) {
                    popupContent()
                }
        }
    }

    @ViewBuilder
    private func popupContent() -> some View {
        ZStack {
            BackgroundBlurView()
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    isPresented.wrappedValue = false
                }

            GeometryReader { geometry in
                popup
                    .environment(\.popupIsPresented, isPresented)
                    .frame(width: geometry.size.width,
                           height: geometry.size.height,
                           alignment: alignment)
                    .shadow(color: .colorShadow, radius: 8)
            }
        }
    }
}

struct BackgroundBlurView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: .extraLight))
        DispatchQueue.main.async {
            view.superview?.superview?.backgroundColor = .clear
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

extension Popup {
    enum Direction {
        case top, bottom

        func offset(popupFrame: CGRect) -> CGFloat {
            switch self {
                case .top:
                    let aboveScreenEdge = -popupFrame.maxY
                    return aboveScreenEdge
                case .bottom:
                    let belowScreenEdge = UIScreen.main.bounds.height - popupFrame.minY
                    return belowScreenEdge
            }
        }
    }
}

extension View {
    func popup<T: View>(
        isPresented: Binding<Bool>,
        alignment: Alignment = .center,
        direction: Popup<T>.Direction = .bottom,
        @ViewBuilder content: () -> T
    ) -> some View {
        modifier(
            Popup(isPresented: isPresented,
                  alignment: alignment,
                  direction: direction,
                  content: content)
        )
    }
}

private extension View {
    func onGlobalFrameChange(_ onChange: @escaping (CGRect) -> Void) -> some View {
        background(GeometryReader { geometry in
            Color.clear.preference(key: FramePreferenceKey.self, value: geometry.frame(in: .global))
        })
        .onPreferenceChange(FramePreferenceKey.self, perform: onChange)
    }

    func print(_ varargs: Any...) -> Self {
        Swift.print(varargs)
        return self
    }
}

private struct FramePreferenceKey: PreferenceKey {
    static let defaultValue = CGRect.zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}

private extension View {
    @ViewBuilder func applyIf<T: View>(_ condition: @autoclosure () -> Bool, apply: (Self) -> T) -> some View {
        if condition() {
            apply(self)
        } else {
            self
        }
    }
}
