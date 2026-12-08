// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import PencilKit
import Kingfisher
//import Firebase

struct PagesView: View {
    // MARK: - View objects
    @Environment(\.undoManager) private var undoManager
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var canvasState: CanvasState
    @ObservedObject var notesState: NotesState
    
    // MARK: - Private properties
    @StateObject private var state = PagesState()
    @State private var columns = 4
    @State private var showSelectIndex: Bool = false
    @State private var isImagePickerPresented: Bool = false
    @State private var selectedIndex: Int = 1
    @State private var importPosition: ImportPosition = .first(index: 0)
    
    
    private let onlyPageAlertData = MessageBannerView.BannerData(
        title: .alertTitle,
        detail: .deleteOnlyPageWarning,
        type: .warning
    )
    
    private let importPagesOrientationAlertData = MessageBannerView.BannerData(
        title: .alertTitle,
        detail: .msgImportPagesOrientationWarning,
        type: .info
    )
    
    private let importImagesOrientationAlertData = MessageBannerView.BannerData(
        title: .alertTitle,
        detail: .msgImportImagesOrientationWarning,
        type: .info
    )
    
    private let zoomOrientationAlertData = MessageBannerView.BannerData(
        title: .alertTitle,
        detail: .msgZoomOrientationWarning,
        type: .info
    )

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
        VStack {
            HeaderPageView(
                mode: .N,
                onBackPressed: { state.onBack() },
                onUndo: { state.onUndo() },
                onRedo: { state.onRedo() },
                isSelecting: $state.isSelecting,
                isFixing: $state.isFixing,
                showGridSelection: $state.showGridSelection,
                showUndoRedo: $state.showUndoRedo,
                isRedoEnabled: $state.isRedoEnabled,
                isUndoEnabled: $state.isUndoEnabled,
                showImportPages: $state.showImportPages,
                showImportImages: $state.showImportImages,
                showZoomIn: $state.showZoomIn,
                showZoomOut: $state.showZoomOut,
                isDocumentPortrait: state.isDocumentPortrait(),
                showImportPagesOrientationAlert: $state.showImportPagesOrientationAlert,
                showImportImagesOrientationAlert: $state.showImportImagesOrientationAlert,
                showZoomOrientationAlert: $state.showZoomOrientationAlert,
                showFixConfirmation: $state.showFixConfirmation
            )
            .frame(height: fixedWindowSize.proportionalHeight(with: .headerTitlesHeightSize))
            
            pagesView()

            if state.isSelecting {
                selectionActions
            }
        }
        .onAppear {
            state.onAppear(
                document: notesState.document,
                canvasState: canvasState,
                currentCanvases: canvasState.canvases,
                currentPage: canvasState.currentPage,
                undoManager: undoManager
            )
        }
        .popup(isPresented: $state.showGridSelection) {
            GridStepperView(columns: $columns)
        }
        .messageBanner(
            show: $state.showOnlyPageAlert,
            data: onlyPageAlertData
        )
        .messageBanner(
            show: $state.showImportPagesOrientationAlert,
            data: importPagesOrientationAlertData
        )
        .messageBanner(
            show: $state.showImportImagesOrientationAlert,
            data: importImagesOrientationAlertData
        )
        .messageBanner(
            show: $state.showZoomOrientationAlert,
            data: zoomOrientationAlertData
        )
        .fullScreenCover(isPresented: $state.showImportPages) {
            PagesImportView(
                totalCanvasCount: state.temporaryCanvases.count
            ) { toImport, startImportPosition in
                state.onImport(importPosition: startImportPosition,
                               toImport: toImport)
            }
        }
        .fullScreenCover(isPresented: $state.showImportImages) {
            ImagesImportView(
                totalCanvasCount: state.temporaryCanvases.count
            ) { toImport, startImportPosition in
                state.onImport(importPosition: startImportPosition,
                               toImport: toImport)
            }
            
        }
        .onChange(of: state.goBack) { oldValue, newValue in
            if newValue {
                presentationMode.wrappedValue.dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    notesState.changeToModeN = true
                }
            }
        }
        .onChange(of: state.isSelecting) { oldValue, newValue in
            state.onModeSelection(isOn: newValue)
        }
        .onChange(of: state.temporaryCanvases.count) {
            importPosition = .first(index: 0)
        }
        .onChange(of: state.showZoomIn) {
            state.onZoomIn()
        }
        .onChange(of: state.showZoomOut) {
            state.onZoomOut()
        }
        .popup(isPresented: $state.showFixConfirmation) {
            ConfirmationView(
                message: .msgZoomAlertWarning,
                actionCancelTitle: .cancel,
                actionAcceptTitle: .active,
                onConfirmAccept: {
                    state.onConfirmFixTools()
                }
            )
        }
       // .analyticsScreen(
         //   name: "Notes - Pages",
           // extraParameters: [
             //   AnalyticsParameterScreenName: "\(type(of: self))",
              //  AnalyticsParameterScreenClass: "\(type(of: self))"
           // ]
       // )
    }
    
    // MARK: - Private views
    private var selectionActions: some View {
        HStack(spacing: 40) {
            //Spacer()
            importPositionSelector
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.grayLight)
                .onTapGesture {
                    showSelectIndex.toggle()
                }
                .popup(isPresented: $showSelectIndex, content: {
                    selectIndex
                })
            ActionButton(
                data: .init(
                    icon: .iconCopyTemplate,
                    foreground: .colorRed,
                    squared: true
                ),
                action: {
                    state.onCopy(importPosition: importPosition)
                }
            )
            .padding(.vertical, .paddingSmall)

            ActionButton(
                data: .init(
                    icon: .iconNotesTrash,
                    foreground: .colorRed,
                    squared: true
                ),
                action: {
                    state.onDelete()
                }
            )
            .padding(.vertical, .paddingSmall)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(Color.grayMediumDark)
    }
    
    private var importPositionSelector: some View {
        VStack(spacing: 20) {
            Text(String.cpoyFromPageTitle)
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
                            (importPosition == ImportPosition.last(index: state.temporaryCanvases.count) ||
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
                        foreground: importPosition == ImportPosition.last(index: state.temporaryCanvases.count) ? .white : .colorTextSecondary,
                        background: importPosition == ImportPosition.last(index: state.temporaryCanvases.count) ? .colorPrimary : .white
                    ), action: {
                        withAnimation {
                            importPosition = .last(index: state.temporaryCanvases.count)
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
                        ForEach(1...state.temporaryCanvases.count, id: \.self) { number in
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
    
    private func pagesView() -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(columns: createColumns(), spacing: 8) {
                pageItemsView()
                
                if !state.isSelecting {
                    AddPageView {
                        state.addPage()
                    }
                    .padding(.all, .paddingSmall)
                }
            }
            .padding([.top, .horizontal], .paddingMedium)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onDrop(of: [.data], delegate: OutsideDropDelegate(changedView: $state.changedView))
    }
    
    private func pageItemsView() -> some View {
        ForEach(state.temporaryCanvases.indices, id: \.self) { index in
            let canvas = state.temporaryCanvases[index]
            
            let image = UIImage(data: canvas.canvasImage)
            let imageResize = image?.resize(to: CGSize(width: canvasState.canvasPageWidth, height: canvasState.canvasPageHeight),
                                            contentMode: .contentFill)
            
            PageItemView(
                pageSize: fixedWindowSize.cgRect.size,
                pageIndex: index,
                totalPages: state.temporaryCanvases.count,
                backimage: imageResize ?? UIImage(),
                image: canvas.compositeImage(
                    in: fixedWindowSize.cgRect,
                    scale: 1.0),
                type: state.isSelecting ? .multipleSelection : .regular,
                isSelected: state.selectedPages.contains(index)
            )
            .onTapGesture {
                state.onPageSelected(canvas: canvas,
                                     index: index)
            }
            .opacity(state.currentPage?.id == state.temporaryCanvases[index].id && state.changedView ? 0.2 : 1)
            .onDrag({
                state.currentPage = state.temporaryCanvases[index]
                state.changedView = false
                return NSItemProvider(object: NSString(string: state.temporaryCanvases[index].id.uuidString))
            })
            .onDrop(of: [.data], delegate: DragRelocateDelegate(item: state.temporaryCanvases[index],
                                                                state: state,
                                                                listData: $state.temporaryCanvases,
                                                                current: $state.currentPage,
                                                                changedView: $state.changedView))
            .contextMenu {
                if !state.isSelecting {
                    Button(String.cleanPage) {
                        state.onCleanPage(index: index)
                    }
                    
                    Button(String.addPageBefore) {
                        state.onAddPage(at: index)
                    }
                    
                    Button(String.addPageAfter) {
                        state.onAddPage(at: index + 1)
                    }
                    
                    Button(String.deletePage) {
                        state.onDeletePage(index: index)
                    }
                }
            }
            .padding(.all, .paddingSmall)
        }
    }
    
    // MARK: - Private functions -
    private func createColumns() -> [GridItem] {
        var gridItems = [GridItem]()
        for _ in 0..<columns {
            gridItems.append(
                GridItem(.flexible(),
                         spacing: 8)
            )
        }
        
        return gridItems
    }
}

struct DragRelocateDelegate: DropDelegate {
    let item: CanvasViewData
    let state: PagesState
    @Binding var listData: [CanvasViewData]
    @Binding var current: CanvasViewData?
    @Binding var changedView: Bool
    
    func dropEntered(info: DropInfo) {
        if current == nil { current = item }
        
        changedView = true
        
        if item != current! {
            let from = listData.firstIndex(of: current!)!
            let to = listData.firstIndex(of: item)!
            if listData[to].id != current!.id {
                withAnimation {
                    state.changePagePosition(from: from, to: to)
                }
            }
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }

    func performDrop(info: DropInfo) -> Bool {
        changedView = false
        self.current = nil
        return true
    }
}

struct OutsideDropDelegate: DropDelegate {
    @Binding var changedView: Bool
    
    func dropEntered(info: DropInfo) {
        changedView = true
    }

    func performDrop(info: DropInfo) -> Bool {
        changedView = false
        return true
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let headerTitlesHeightSize: CGFloat = 176
    static let paddingMedium: CGFloat = 16
    static let paddingSmall: CGFloat = 8
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 8
}

struct PagesView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { proxy in
                PagesView(canvasState: canvasState, notesState: notesState)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

