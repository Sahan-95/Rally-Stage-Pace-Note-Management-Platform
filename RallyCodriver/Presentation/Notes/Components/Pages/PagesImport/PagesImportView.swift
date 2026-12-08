// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
//import Firebase

enum ImportPosition {
    case first(index: Int)
    case last(index: Int)
    case index(index: Int)

    static func ==(lhs: ImportPosition, rhs: ImportPosition) -> Bool {
        switch (lhs, rhs) {
            case (.first, .first): return true
            case (.last, .last): return true
            case (.index(_), .index(_)): return true
            default: return false
        }
    }
}

struct PagesImportView: View {
    // MARK: - View objects
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var state: PagesImportState = PagesImportState()

    // MARK: - Public properties
    var totalCanvasCount: Int
    var onImport: (_ toImport: [CanvasViewData], _ importPosition: ImportPosition) -> Void

    // MARK: - Private properties
    @State private var showSelectIndex: Bool = false
    @State private var selectedIndex: Int = 1
    @State private var importPosition: ImportPosition = .first(index: 0)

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
        VStack(spacing: 0) {
            header

            FoldersView(state: state.foldersState)
                .frame(height: fixedWindowSize.height * 0.3)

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
        .popup(isPresented: $showSelectIndex, content: {
            selectIndex
        })
        .messageBanner(show: $state.showMessageBanner,
                       data: state.messageBannerData)
        //.analyticsScreen(
            //name: "Notes - Import Pages",
            //extraParameters: [
              // AnalyticsParameterScreenName: "\(type(of: self))",
              // AnalyticsParameterScreenClass: "\(type(of: self))"
            //]
       // )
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
                                format: .importPagesButton,
                                state.selectedCanvases.count
                            )
                        )
                    ) {
                        onImport(state.toImport, importPosition)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(state.selectedCanvases.isEmpty)
                    .padding(.leading)

                    Spacer()

                    ActionButton(
                        data: ActionButtonData(
                            title: state.isSelectedAll ? .deselectAll : .selectAll
                        )
                    ) {
                        if state.isSelectedAll {
                            state.deselectAll()
                        } else {
                            state.selectAll()
                        }
                    }
                    .padding(.trailing)
                    .disabled(!state.isFileSelected)
                }
                .padding(.vertical)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .leading)

                Text(String.importTitle)
                    .font(titleFont)
                    .foregroundColor(.colorTextPrimary)
                    .frame(maxWidth: .infinity,
                           alignment: .center)
            }
        }
        .padding(.vertical)
        .padding(.trailing)
        .frame(maxWidth: .infinity)
        .frame(height: fixedWindowSize.proportionalHeight(with: .componentHeight),
               alignment: .center)
        .background(Color.colorTextTabbar.opacity(Double(.backgroundOpacity)))
    }

    private var pagesView: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(
                columns: .init(repeating: .init(), count: 4),
                spacing: .padding
            ) {
                ForEach(state.canvases.indices, id: \.self) { index in
                    let canvas = $state.canvases[index].wrappedValue

                    PageItemView(
                        pageSize: fixedWindowSize.cgRect.size,
                        pageIndex: index,
                        totalPages: state.canvases.count,
                        backimage: UIImage(data: canvas.canvasImage) ?? UIImage(),
                        image: canvas.canvasRendition.image(from: fixedWindowSize.cgRect,
                                                            scale: 1.0),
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

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let componentHeight: CGFloat = 136
    static let backgroundOpacity: CGFloat = 0.15
    static let paddingMedium: CGFloat = 16
    static let padding: CGFloat = 8
    static let cornerRadius: CGFloat = 8
}

struct PagesImportView_Previews: PreviewProvider {
    static var previews: some View {
        PagesImportView(totalCanvasCount: 5) { _, _ in

        }
    }
}
