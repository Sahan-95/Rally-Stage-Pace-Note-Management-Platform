// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import Kingfisher

struct ButtonCodriverLogo: View {
    // MARK: - Public properties
    @Binding var logoURL: URL?
    @Binding var logoUpdate: Bool?
    var logoSelected: ((URL?) -> Void)? = nil
    var logoChanged: ((URL?) -> Void)? = nil
    var logoRemoved: (() -> Void)? = nil

    // MARK: - Private properties
    @State private var isImagePickerPresented = false
    @StateObject private var imageLoader = ImageLoader()
    
    // MARK: - View body
    var body: some View {
        Button(action: {
            isImagePickerPresented.toggle()
            logoSelected?(self.logoURL)
        }, label: {
            RoundedRectangle(cornerRadius: .cornerRadius)
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                .foregroundColor(.colorBackgroundGrayDarkerLight)
                .frame(height: fixedWindowSize.proportionalHeight(with: 280))
                .frame(maxWidth: .infinity)
                .overlay(
                    selectedLogoView()
                        .padding(8)
                )
        })
        .sheet(isPresented: $isImagePickerPresented) {
            ImagePicker(selectedImage:$logoURL, imageUpdate: $logoUpdate)
        }
        .contextMenu {
            Button(action: {
                isImagePickerPresented.toggle()
            }, label: {
                Text(String.changeLogo)
                    .font(.medium16)
            })
            
            Button(action: {
                logoRemoved?()
            }, label: {
                Text(String.removeLogo)
                    .font(.medium16)
            })
        }
        .onAppear {
            imageLoader.loadImage(from: logoURL)
        }
        .onChange(of: logoURL) { newValue in
            imageLoader.loadImage(from: newValue)
        }
    }
    
    // MARK: - Private views
    private func selectedLogoView() -> some View {
        VStack(alignment: .center, spacing: .itemsPadding) {
            if let image = imageLoader.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Image.iconAdd
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(.colorBackgroundGrayDarkerLight)
                    .padding()
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let logoHeight: CGFloat = 166
    static let cornerRadius: CGFloat = 8
    static let itemsPadding: CGFloat = 8
    static let frameLogoHeight: CGFloat = 166
    static let frameLogoWidth: CGFloat = 166
}

// MARK: - View previews
struct ButtonCodriverLogo_Previews: PreviewProvider {
    @State private static var logoOnAction: URL?
    @State private static var logoUpdate: Bool?

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .center) {
                    ButtonCodriverLogo(logoURL: $logoOnAction, logoUpdate: $logoUpdate)
                        .previewLayout(PreviewLayout.sizeThatFits)

                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}


struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: URL?
    @Binding var imageUpdate: Bool?
    @Environment(\.presentationMode) private var presentationMode

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let imagePicker = UIImagePickerController()
        imagePicker.delegate = context.coordinator
        imagePicker.sourceType = .photoLibrary
        imagePicker.allowsEditing = true
        return imagePicker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]
        ) {
            if let imageURL = info[.imageURL] as? URL {
                parent.selectedImage = imageURL
                parent.imageUpdate = true
            }

            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

class ImageLoader: ObservableObject {
    @Published var image: UIImage?
    
    @MainActor private var cloudManager = CloudManager.shared
    
    func loadImage(from url: URL?) {
        guard let url = url else {
            print("URL is nil")
            self.image = nil
            return
        }
        
        Task {
            do {
                let data: Data?
                
                let relativePath = try await self.cloudManager.relativeCloudPath(url)
                if (relativePath == .rootError) {
                    data = try Data(contentsOf: url)
                }
                else {
                    data = try await self.cloudManager.load(at: relativePath)
                }
                
                if let image = UIImage(data: data!) {
                    DispatchQueue.main.async {
                        self.image = image
                    }
                } else {
                    print("Failed to decode image data")
                    DispatchQueue.main.async {
                        self.image = nil
                    }
                }
            } catch {
                print("Failed to load image data from file: \(error)")
                DispatchQueue.main.async {
                    self.image = nil
                }
            }
        }
    }
}
