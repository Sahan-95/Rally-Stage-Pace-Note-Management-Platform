// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import _PhotosUI_SwiftUI
//import Firebase

struct ImagesImportView: View {
    // MARK: - View objects
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var state: ImagesImportState = ImagesImportState()

    // MARK: - Public properties
    var totalCanvasCount: Int
    var onImport: (_ toImport: [CanvasViewData], _ importPosition: ImportPosition) -> Void
    
    // MARK: - Private properties
    @State private var showSelectIndex: Bool = false
    @State private var selectedIndex: Int = 1
    @State private var importPosition: ImportPosition = .first(index: 0)
    @State private var selectedImages: [Data] = []
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedPDFURL: URL?
    @State private var isButtonEnabled = false
    @State private var showLoadingIndicator = true
    
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold18
            case iPadSizes.big.rawValue...:
                return .bold22
            default:
                return .bold18
        }
    }
    
    private var titleButtonFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold18
            case iPadSizes.big.rawValue...:
                return .bold20
            default:
                return .bold18
        }
    }

    private var subtitleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .regular16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .regular18
            case iPadSizes.big.rawValue...:
                return .regular22
            default:
                return .regular18
        }
    }

    // MARK: - View body
    var body: some View {
        VStack(spacing: 0) {
            header

            pagesView

            Spacer()

            importPositionSelector
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.grayLight)
                .onTapGesture {
                    showSelectIndex.toggle()
                }
        }
        .overlay {
            if state.showLoadingImport || state.showLoadingSelect {
                ZStack {
                    Color.white.opacity(0.6)
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity
                        )
                        .ignoresSafeArea(.all)
                    
                    LottieView(
                        lottieFile: .loadingAnimation,
                        loop: true
                    )
                    .frame(
                        maxWidth: 100,
                        maxHeight: 100
                    )
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                isButtonEnabled = true
                showLoadingIndicator = false
            }
        }
        .popup(isPresented: $showSelectIndex, content: {
            selectIndex
        })
        .messageBanner(show: $state.showMessageBanner,
                       data: state.messageBannerData)
        //.analyticsScreen(
           // name: "Notes - Import Images",
            //extraParameters: [
              // AnalyticsParameterScreenName: "\(type(of: self))",
              // AnalyticsParameterScreenClass: "\(type(of: self))"
           // ]
        //)
        .sheet(isPresented: $state.showDocumentPicker) {
            DocumentPickerView(allowsMultipleSelection: false) {
                state.onDocumentSelected($0)
            }
        }
    }

    // MARK: - Private views
    private var importPositionSelector: some View {
        VStack(spacing: 20) {
            Text(String.importFromPageTitle)
                .font(titleFont)
                .foregroundColor(.colorTextTabbar)

            HStack(spacing: 20) {
                ActionButton(
                    data: .init(
                        title: .importStart.uppercased(),
                        foreground: importPosition == ImportPosition.first(index: 0) ? .white : .colorTextSecondary,
                        background: importPosition == ImportPosition.first(index: 0) ? .colorPrimary : .white
                    ),
                    action: {
                        withAnimation {
                            importPosition = .first(index: 0)
                        }
                    }
                )

                HStack {
                    Text(String.fromPage.uppercased())
                        .font(titleFont)
                        .foregroundColor(
                            (importPosition == ImportPosition.last(index: totalCanvasCount) ||
                             importPosition == ImportPosition.first(index: 0)) ? .colorTextSecondary : .white
                        )
                        .padding()
                    switch importPosition {
                        case .index(let positionIndex):
                            HStack {
                                Text(positionIndex.description)
                                    .font(titleFont)
                                    .foregroundColor(.colorTextTabbar)
                                    .padding(4)
                                    .padding(.horizontal)
                            }
                            .background(Color.white)
                            .cornerRadius(.cornerRadius)
                            .padding(.trailing)
                        default:
                            EmptyView()
                    }
                }
                .frame(
                    height: fixedWindowSize.proportionalHeight(with: 88)
                )
                .frame(maxWidth: .infinity)
                .background(importPosition == ImportPosition.index(index: 0) ? Color.colorPrimary : Color.white)
                .overlay{
                    RoundedRectangle(cornerRadius: .cornerRadius)
                        .stroke(Color.colorBackgroundGray, lineWidth: 1)
                }
                .cornerRadius(.cornerRadius)

                ActionButton(
                    data: .init(
                        title: .importEnd.uppercased(),
                        foreground: importPosition == ImportPosition.last(index: totalCanvasCount) ? .white : .colorTextSecondary,
                        background: importPosition == ImportPosition.last(index: totalCanvasCount) ? .colorPrimary : .white
                    ), action: {
                        withAnimation {
                            importPosition = .last(index: totalCanvasCount)
                        }
                    }
                )
            }
        }
    }

    private var selectIndex: some View {
        VStack {
            Spacer()

            VStack(spacing: .padding) {
                Text(String.selectStartingPage)
                    .font(.bold22)
                    .foregroundColor(.colorTextTabbar)
                    .padding(.top)
                    .padding(.horizontal)

                VStack(alignment: .center) {
                    Picker("", selection: $selectedIndex) {
                        ForEach(1...totalCanvasCount, id: \.self) { number in
                            Text(number.description)
                                .font(.bold20)
                                .foregroundColor(Color.colorTextTabbar)
                        }
                    }
                    .pickerStyle(.wheel)
                    .labelsHidden()
                }
                .padding(.vertical, .padding)
                .padding(.horizontal)
                .frame(maxWidth: fixedWindowSize.width / 2)
                .background(Color.colorBackgroundGrayLight)

                HStack(spacing: .padding) {
                    ActionButton(data: .init(title: String.continue)) {
                        showSelectIndex.toggle()
                        importPosition = .index(index: selectedIndex)
                    }
                }
            }
            .padding(.vertical)
            .background(Color.white)
            .cornerRadius(.cornerRadius)

            Spacer()
        }
        .padding(.horizontal)
    }

    private var header: some View {
        VStack(alignment: .leading) {
            ZStack {
                HStack(alignment: .center, spacing: 0) {
                    BackButtonView(showLogo: false) {
                        presentationMode.wrappedValue.dismiss()
                    }

                    ActionButton(
                        data: .init(
                            title: String(
                                format: .importImagesButton,
                                state.selectedCanvases.count
                            )
                        )
                    ) {
                        state.showLoadingImport.toggle()
                    }
                    .disabled(state.selectedCanvases.isEmpty)
                    .padding(.leading)

                    Spacer()
                    
                    pdfButton
                    
                    Spacer(minLength: .padding)
                    
                    imagesPickerButton
                }
                .onChange(of: selectedItems) {
                    Task {
                        state.showLoadingSelect = true
                        selectedImages.removeAll()
                        
                        for (idx, item) in selectedItems.enumerated() {
                            if let imageData = try? await item.loadTransferable(type: Data.self) {
                                selectedImages.append(imageData)
                                if idx == selectedItems.endIndex - 1 {
                                    state.addImages(images: selectedImages)
                                }
                            }
                        }
                    }
                }
                .onChange(of: state.showLoadingImport) {
                    Task {
                        onImport(state.toImport, importPosition)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .padding(.vertical)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .leading)
            }
        }
        .padding(.vertical)
        .padding(.trailing)
        .frame(maxWidth: .infinity)
        .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeight),
               alignment: .center)
        .background(Color.colorTextTabbar.opacity(Double(.backgroundOpacity)))
    }

    private var pdfButton: some View {
        Button(action: {
            state.showDocumentPicker = true
        }) {
            HStack {
                if showLoadingIndicator {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                }
                Text(String.selectPDF)
                    .font(titleButtonFont)
                    .foregroundColor(isButtonEnabled ? .colorPrimary : .gray)
                    .padding(.horizontal, .verticalPadding)
            }
        }
        .padding(.vertical, .verticalPadding)
        .padding(.horizontal, fixedWindowSize.proportionalWidth(with: .horizontalPadding))
        .frame(
            height: fixedWindowSize.proportionalHeight(with: .buttonHeight)
        )
        .background(.white)
        .cornerRadius(.cornerRadius)
        .overlay {
            RoundedRectangle(cornerRadius: .cornerRadius)
                .stroke(Color.colorBackgroundGray, lineWidth: 1)
        }
        .disabled(!isButtonEnabled)
    }

    private var imagesPickerButton: some View {
        PhotosPicker(selection: $selectedItems, matching: .images) {
            Text(String.selectImages)
                .font(titleButtonFont)
                .foregroundColor(.colorPrimary)
                .padding(.horizontal, .verticalPadding)
        }
        .padding(.vertical, .verticalPadding)
        .padding(.horizontal, fixedWindowSize.proportionalWidth(with: .horizontalPadding))
        .frame(
            height: fixedWindowSize.proportionalHeight(with: .buttonHeight)
        )
        .background(.white)
        .cornerRadius(.cornerRadius)
        .overlay{
            RoundedRectangle(cornerRadius: .cornerRadius)
                .stroke(Color.colorBackgroundGray, lineWidth: 1)
        }
    }

    private var pagesView: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(
                columns: .init(repeating: .init(), count: 4),
                spacing: .padding
            ) {
                ForEach(state.canvases.indices, id: \.self) { index in
                    let canvas = $state.canvases[index].wrappedValue
                    let backImage = UIImage(data: canvas.canvasImage)
                    
                    PageItemView(
                        pageSize: fixedWindowSize.cgRect.size,
                        pageIndex: index,
                        totalPages: state.canvases.count,
                        backimage: backImage?.resizeWithScaleAspectFitMode(to: fixedWindowSize.cgRect.size) ?? UIImage(),
                        image: canvas.canvasRendition.image(from: fixedWindowSize.cgRect, scale: 1.0),
                        type: .rangeSelection,
                        isSelected: state.selectedCanvases.contains(index)
                    )
                    .onTapGesture {
                        if state.selectedCanvases.contains(index) {
                            state.selectedCanvases.removeAll { $0 == index }
                        } else {
                            state.selectedCanvases.append(index)
                        }
                    }
                }
            }
            .padding([.top, .horizontal], .paddingMedium)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

private extension String {
    static let loadingAnimation: String = "loading"
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 136
    static let backgroundOpacity: CGFloat = 0.15
    static let paddingMedium: CGFloat = 16
    static let padding: CGFloat = 8
    static let cornerRadius: CGFloat = 8
    static let horizontalPadding: CGFloat = 12
    static let verticalPadding: CGFloat = 24
    static let buttonHeight: CGFloat = 88
}

struct ImagesImportView_Previews: PreviewProvider {
    static var previews: some View {
        ImagesImportView(totalCanvasCount: 5) { _, _ in

        }
    }
}
