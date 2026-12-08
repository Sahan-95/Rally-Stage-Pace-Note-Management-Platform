// Copyright ©2023 Rally Innovation. All rights reserved.

import SwiftUI

struct EditingBarView: View {
    // MARK: - View objects
    @Environment(\.mainWindowSize) private var mainWindowSize
    @Environment(\.undoManager) private var undoManager
    
    // MARK: - Public properties
    @Binding var canvas: [CanvasView]
    @State var penColor: Color = .black
    @State var markerColor: Color = .yellow
    @State var correctorColor: Color = .brown
    @State var eraserGirth: Double = 4.0
    @State var pencilGirth: Double = 4.0

    var onToolAction: (() -> ())?
    var onNewPage: () -> Void

    // MARK: - Private properties
    @State private var canUndo = false
    @State private var canRedo = false
    @State private var changed = false
    private let undoObserver = NotificationCenter.default.publisher(for: .NSUndoManagerCheckpoint)

    // MARK: - View body
    var body: some View {
        HStack {
            HStack {
                Group {
                    // Pen
                    DropdownPickerIconView(
                        label: { _, value in
                            colorCircle(color: value)
                                .asAnyView
                        },
                        action: { value in
                            onToolAction?()
                            canvas.setPen(color: value)
                        },
                        selectedValue: $penColor,
                        values: .constant([Color.black, Color.red, Color.blue]),
                        icon: .constant(Image.iconNotesPencil))
                    
                    // Marker
                    DropdownPickerIconView(
                        label: { _, value in
                            colorCircle(color: value)
                                .asAnyView
                        },
                        action: { value in
                            onToolAction?()
                            canvas.setMarker(color: value)
                        },
                        selectedValue: $markerColor,
                        values: .constant([Color.yellow, Color.green]),
                        icon: .constant(Image.iconNotesMarker))
                    
                    // Corector
                    DropdownPickerIconView(
                        label: { _, value in
                            colorCircle(color: value)
                                .asAnyView
                        },
                        action: { value in
                            onToolAction?()
                            canvas.setCorrector(color: value)
                        },
                        selectedValue: $correctorColor,
                        values: .constant([Color.brown, Color.yellow]),
                        icon: .constant(Image.iconNotesCorrector))
                    
                    // Eraser
                    DropdownPickerIconView(
                        label: { index, value in
                            girthCircle(index: index)
                                .asAnyView
                        },
                        action: { value in
                            onToolAction?()
                            canvas.setEraser(width: value)
                        },
                        selectedValue: $eraserGirth,
                        values: .constant([4, 8, 16, 32]),
                        icon: .constant(Image.iconNotesEraser))
                    
                    // Pencil Girth
                    DropdownPickerAnyViewView(
                        label: { index, value in
                            girthRectangle(index: index)
                                .asAnyView
                        },
                        action: { value in
                            onToolAction?()
                            canvas.setWidth(width: value)
                        },
                        selectedValue: $pencilGirth,
                        values: .constant([1, 6, 18, 32]),
                        icon: .constant(
                            RectangleGirth(girth: $pencilGirth)
                        )
                    )
                }
                
                Group {
                    // Selection
                    SquaredButton(icon: .iconNotesSelection,
                                  backgroundColor: .white) {

                        onToolAction?()
                        canvas.setLasso()
                    }

                    // Undo
                    SquaredButton(icon: .iconNotesUndo,
                                  backgroundColor: .white) {
                        onToolAction?()
                        undoManager?.undo()
                    }
                                  .disabled(!canUndo)
                                  .opacity(canUndo ? 1: 0.5)
                    
                    // Redo
                    SquaredButton(icon: .iconNotesRedo,
                                  backgroundColor: .white) {
                        onToolAction?()
                        undoManager?.redo()
                    }
                                  .disabled(!canRedo)
                                  .opacity(canRedo ? 1: 0.5)

                    // Pages
                    SquaredButton(icon: .iconNotesPages,
                                  backgroundColor: .white) {
                        onToolAction?()
                        onNewPage()
                    }
                }
                
                Spacer()

                // TODO: Remove sample data
                NoteTitleView(currentPage: 1,
                              totalPages: $canvas.wrappedValue.count,
                              name: "NoteName",
                              tripTotal: "23.234")
            }
            .padding(.all, .padding)
        }
        .background(Color.grayDark)
        .onChange(of: self.changed) { newValue in
            self.canRedo = self.undoManager?.canRedo ?? false
        }
        .onReceive(undoObserver) { _ in
            self.canUndo = self.undoManager?.canUndo ?? false
            self.changed.toggle()
        }
    }
}

// MARK: - Private views
private func colorCircle(color: Color) -> some View {
    Circle()
        .foregroundColor(color)
        .frame(
            width: 30,
            height: 30)
        .overlay(Circle().stroke(Color.colorBackgroundGray, lineWidth: 2))
        .padding([.top, .bottom], 8)
}

private func girthCircle(index: Int) -> some View {
    let sizes: [CGFloat] = [8, 16, 24, 32]
    return Circle()
        .foregroundColor(.white)
        .frame(
            width: sizes[index],
            height: sizes[index])
        .overlay(Circle().stroke(Color.colorBackgroundGray, lineWidth: 2))
        .padding([.top, .bottom], 8)
}

private func girthRectangle(index: Int) -> some View {
    let sizes: [CGFloat] = [2, 4, 8, 16]
    return Rectangle()
        .foregroundColor(.black)
        .frame(
            width: 30,
            height: sizes[index])
        .padding([.top, .bottom], 8)
}

private struct RectangleGirth: View {
    @Binding var girth: Double
    var body: some View {
        Rectangle()
            .foregroundColor(.black)
            .frame(
                width: 30,
                height: girth)
            .padding([.top, .bottom], 8)
    }
}


// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSizeRatio: CGFloat = 0.0435
    static let widthSizeRatio: CGFloat = 0.058
    static let circleHeightSizeRatio: CGFloat = 0.0139
    static let circleWidthSizeRatio: CGFloat = 0.0185
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 8
}

struct EditingBarView_Previews: PreviewProvider {
    static var previews: some View {
        GeometryReader { proxy in
            EditingBarView(canvas: .constant(.init())) {
                
            }
            .environment(\.mainWindowSize, proxy.size)
        }
    }
}
