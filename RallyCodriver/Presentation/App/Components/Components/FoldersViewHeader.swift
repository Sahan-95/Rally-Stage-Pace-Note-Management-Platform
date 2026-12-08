// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack
import UniformTypeIdentifiers

struct FoldersViewHeader: View {
    // MARK: - View objects
    @EnvironmentObject private var navigationRouter: NavigationRouter
    @ObservedObject var state: FoldersState

    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold18
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold22
            case iPadSizes.big.rawValue...:
                return .bold26
            default:
                return .bold22
        }
    }

    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if state.isHeaderAvailable {
                contentHeaderView
            }
            navigationHeaderView
        }
    }

    // MARK: - Private views
    private var contentHeaderView: some View {
        HStack(alignment: .center,
               spacing: fixedWindowSize.proportionalWidth(with: .horizontalSpacing)) {
            Text(String.documentsFiles.uppercased())
                .font(titleFont)
                .foregroundColor(.white)
                .padding(.horizontal,
                         fixedWindowSize.proportionalWidth(with: .horizontalPadding))

            if state.searchText.isEmpty {
                ActionButton(
                    data: ActionButtonData(
                        title: state.createFolderTitle.uppercased(),
                        icon: Image.iconfolder
                    )
                ) {
                    state.onCreateFolderPressed()
                }
            }

            searchView
        }
        .frame(maxWidth: .infinity)
        .frame(height: fixedWindowSize.proportionalHeight(with: .headerHeight))
    }

    private var navigationHeaderView: some View {
        ScrollView {
            HStack(alignment: .center, spacing: 20) {
                if !state.isSearching {
                    // Button go to root folder
                    navigationHomeButtonView()
                }

                if !state.isSearching {
                    // Buttons navigation stack
                    ForEach(state.archivesNavigationStack.indices, id: \.self) { index in
                        if let archive = state.archivesNavigationStack[safe: index] {
                            navigationStackView(index: index, archive)
                        }
                    }
                } else {
                    headerSearchingView
                }
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .leading)
            .frame(height: fixedWindowSize.proportionalHeight(with: 94))
        }
        .frame(height: fixedWindowSize.proportionalHeight(with: 94))
        .background(Color.white)
    }

    private func navigationHomeButtonView() -> some View {
        Button {
            state.onFolderNavigationRoot()
        } label: {
            Image.iconTabbarHome
                .resizable()
                .renderingMode(.template)
                .aspectRatio(contentMode: .fit)
                .foregroundColor(.colorPrimary)
                .frame(width: fixedWindowSize.proportionalWidth(with: 56))
        }
    }

    private func navigationStackView(index: Int, _ archive: any ArchiveProtocol) -> some View {
        HStack(alignment: .center, spacing: 20) {
            Image.iconNavigationNext
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: fixedWindowSize.proportionalHeight(with: 32))

            Button {
                state.onFolderNavigationStack(index: index, archive)
            } label: {
                Text(archive.name)
                    .font(.bold18)
                    .foregroundColor(.colorPrimary)
            }
        }
    }

    private var searchView: some View {
        TextField(String.searchFieldTitle, text: $state.searchText)
            .padding(.horizontal)
            .textInputAutocapitalization(.never)
            .font(.regular20)
            .frame(height: fixedWindowSize.proportionalHeight(with: .searchComponentHeight))
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .background(Color.white)
            .overlay(
                HStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: .cornerRadius,
                                     style: .circular)
                    .fill(Color.colorPrimary)
                    .frame(width: fixedWindowSize.proportionalWidth(with: .searchComponentHeight))
                    .shadow(radius: 4)
                    .overlay {
                        Image.iconSearch
                            .resizable()
                            .foregroundColor(.white)
                            .scaledToFit()
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity)
                            .padding(.iconSearchPadding)
                    }
                }
            )
            .cornerRadius(.cornerRadius)
            .padding()
            .onChange(of: state.searchText) { newValue in
                if newValue.count <= Constants.charactersFilenameLimit {
                    state.onPerformSearch(newValue)
                } else {
                    state.searchText = String(newValue.prefix(Constants.charactersFilenameLimit))
                }
            }
    }

    private var headerSearchingView: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                Text(String.searchResultTitle)
                    .font(.bold16)
                    .foregroundColor(.colorTextTabbar)
                Text(" \"\(state.searchText.uppercased())\"")
                    .font(.bold16)
                    .foregroundColor(.colorPrimary)
            }
            .frame(maxWidth: .infinity,
                   alignment: .center)
            .padding(.horizontal)

            Button {
                dismissKeyboard()
                state.onSearchClosePressed()
            } label: {
                Image.iconClose
                    .resizable()
                    .scaledToFit()
                    .frame(width: .iconSearchCloseSize,
                           height: .iconSearchCloseSize,
                           alignment: .center)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let headerHeight: CGFloat = 124
    static let searchComponentHeight: CGFloat = 88
    static let horizontalSpacing: CGFloat = 20
    static let horizontalPadding: CGFloat = 80
    static let componentPadding: CGFloat = 2
    static let titlePadding: CGFloat = 8
    static let itemsSpacing: CGFloat = 0
    static let cornerRadius: CGFloat = 8
    static let actionOptionsPadding: CGFloat = 16
    static let iconSearchPadding: CGFloat = 12
    static let iconSearchCloseSize: CGFloat = 40
}

// MARK: - View Previews
struct FoldersViewHeader_Previews: PreviewProvider {
    static private let state = FoldersState(foldersOriginType: .codriver,
                                            foldersViewerType: .viewer)

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                FoldersViewHeader(state: state)
                    .frame(maxHeight: .infinity,
                           alignment: .top)
                    .padding(20)
            }
            .environmentObject(NavigationRouter(navStack: .init()))
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}

