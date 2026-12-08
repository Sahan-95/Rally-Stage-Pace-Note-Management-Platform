// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct ZoomableImageView: View {
    @Environment(\.presentationMode) var presentationMode
    var title: String? = nil
    var image: URL

    @State private var scale: CGFloat = 1
    @State private var lastScale: CGFloat = 1
    @State private var offset: CGPoint = .zero
    @State private var lastTranslation: CGSize = .zero
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BackHeaderView(showOKSOS: false, title: title, onBackPressed:  {
                withAnimation {
                    presentationMode.wrappedValue.dismiss()
                }
            })
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .background(Color.grayMediumDark)

            contentImage
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .topLeading)
        .background(Color.white)
    }

    public var contentImage: some View {
        GeometryReader { proxy in
            ZStack {
                Image(uiImage: loadImage())
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaleEffect(scale)
                    .offset(x: offset.x, y: offset.y)
                    .gesture(makeDragGesture(size: proxy.size))
                    .gesture(makeMagnificationGesture(size: proxy.size))
            }
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
        }
    }

    // MARK: - Private functions
    private func makeMagnificationGesture(size: CGSize) -> some Gesture {
        MagnificationGesture()
            .onChanged { value in
                let delta = value / lastScale
                lastScale = value

                // To minimize jittering
                if abs(1 - delta) > 0.01 {
                    scale *= delta
                }
            }
            .onEnded { _ in
                lastScale = 1
                if scale < 1 {
                    withAnimation {
                        scale = 1
                    }
                }
                adjustMaxOffset(size: size)
            }
    }

    private func makeDragGesture(size: CGSize) -> some Gesture {
        DragGesture()
            .onChanged { value in
                let diff = CGPoint(
                    x: value.translation.width - lastTranslation.width,
                    y: value.translation.height - lastTranslation.height
                )
                offset = .init(x: offset.x + diff.x, y: offset.y + diff.y)
                lastTranslation = value.translation
            }
            .onEnded { _ in
                adjustMaxOffset(size: size)
            }
    }

    private func adjustMaxOffset(size: CGSize) {
        let maxOffsetX = (size.width * (scale - 1)) / 2
        let maxOffsetY = (size.height * (scale - 1)) / 2

        var newOffsetX = offset.x
        var newOffsetY = offset.y

        if abs(newOffsetX) > maxOffsetX {
            newOffsetX = maxOffsetX * (abs(newOffsetX) / newOffsetX)
        }
        if abs(newOffsetY) > maxOffsetY {
            newOffsetY = maxOffsetY * (abs(newOffsetY) / newOffsetY)
        }

        let newOffset = CGPoint(x: newOffsetX, y: newOffsetY)
        if newOffset != offset {
            withAnimation {
                offset = newOffset
            }
        }
        self.lastTranslation = .zero
    }

    private func loadImage() -> UIImage {
        do {
            let imageData = try Data(contentsOf: image)
            return UIImage(data: imageData) ?? UIImage()
        } catch {
            // Handle error loading image
        }
        return UIImage()
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let logoWidth: CGFloat = 208
    static let logoHeight: CGFloat = 88
}

struct ZoomableImageView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                ZoomableImageView(title: "Foto",
                                  image: URL(filePath: ""))
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
