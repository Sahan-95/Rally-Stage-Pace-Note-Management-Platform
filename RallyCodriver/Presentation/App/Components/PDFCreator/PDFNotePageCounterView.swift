// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit

struct PDFNotePageCounterView: View {
    // MARK: - Public properties
    var currentIndex: Int
    var canvasCount: Int
    var pageCounterAlignment: Alignment
    var pageCounterDirection: PageCounterType

    // MARK: - Private properties
    private var counterText: String {
        switch pageCounterDirection {
            case .backward:
                return "\(canvasCount - (currentIndex - 1)) / \(canvasCount)"
            case .foward:
                return "\(currentIndex == 0 ? 1 : currentIndex) / \(canvasCount)"
        }
    }

    // MARK: - View body
    var body: some View {
        ZStack() {
            Text(counterText)
                .font(.bold20)
                .foregroundColor(.colorTextPrimary)
                .padding(.horizontal, .linesPadding)
                .padding(.vertical, 4)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: pageCounterAlignment)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let linesPadding: CGFloat = 16
}

struct PDFNotePageCounterView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                PDFNotePageCounterView(currentIndex: 1,
                                       canvasCount: 12,
                                       pageCounterAlignment: .bottomTrailing,
                                       pageCounterDirection: .foward)
            }
            .frame(
                width: Constants.pdfImageRect.width,
                height: Constants.pdfImageRect.height
            )
            .background(Color.colorBackgroundLightest)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
