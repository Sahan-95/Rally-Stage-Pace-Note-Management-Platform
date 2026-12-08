// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct ToolTypeSelectorView: View {
    // MARK: - Public properties
    @Binding var tool: CanvasTool
    var onTypeTap: () -> Void
    
    // MARK: - Private properties
    @State private var selectableTools: [Image] = [
        .iconNotesPencilStroke,
        .iconNotesMarkerStroke,
        .iconNotesCorrectorStroke,
        .iconNotesEraser,
        .iconNotesChronoDark
    ]
    
    // MARK: - View body
    var body: some View {
        VStack(spacing: .paddingBig) {
            ForEach(selectableTools.indices, id: \.self) { index in
                toolButton(index: index)
            }
        }
    }
    
    // MARK: - Private views
    private func toolButton(index: Int) -> some View {
        Button {
            withAnimation {
                changeTool(index: index)
                onTypeTap()
            }
        } label: {
            selectableTools[index]
                .resizable()
                .frame(
                    width: fixedWindowSize.proportionalWidth(with: .colorSize),
                    height: fixedWindowSize.proportionalHeight(with: .colorSize)
                )
                .padding(.vertical, .smallPadding)
        }
    }
    
    // MARK: - Private functions
    private func changeTool(index: Int) {
        switch index {
            case 0:
                tool =  Constants.penDefault
            case 1:
                tool = Constants.markerDefault
            case 2:
                tool = Constants.correctorDefault
            case 3:
                tool = Constants.pixelEraserDefault
            case 4:
                tool = Constants.splitDefault
            default:
                tool = Constants.penDefault
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let colorPickerSize: CGFloat = 60
    static let colorSize: CGFloat = 60
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 8
    static let smallPadding: CGFloat = 4
    static let paddingBig: CGFloat = 16
}
struct ToolTypeSelectorView_Previews: PreviewProvider {
    static var previews: some View {
        ToolTypeSelectorView(tool: .constant(tool), onTypeTap: {})
    }
}
