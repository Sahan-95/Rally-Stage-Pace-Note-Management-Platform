// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct MainTabbarView<T: TabBarItemProtocol>: View {
    // MARK: - Private properties
    @Binding private var selected: T
    private var tabItems: [T]
    private var showTabsDivider: Bool
    private var showTopLine: Bool
    private var isSmallSize: Bool

    private var tabItemsCount: CGFloat {
        CGFloat(tabItems.count)
    }


    // MARK: - Initializers
    init(tabItems: [T],
         selected: Binding<T>,
         showTabsDivider: Bool = true,
         showTopLine: Bool = true,
         isSmallSize: Bool = false) {
        UITabBar.appearance().isHidden = true
        self.tabItems = tabItems
        self._selected = selected
        self.showTabsDivider = showTabsDivider
        self.showTopLine = showTopLine
        self.isSmallSize = isSmallSize
    }

    // MARK: - View body
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if showTopLine {
                Rectangle()
                    .foregroundColor(.colorPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: fixedWindowSize.proportionalHeight(with: .lineHeight))
            }

            HStack(alignment: .center, spacing: 0) {
                ForEach(tabItems, id: \.self) { value in
                    if showTabsDivider && value != tabItems.first {
                        Rectangle()
                            .foregroundColor(Color.colorBackgroundGray)
                            .frame(width: 1,
                                   height: fixedWindowSize.proportionalHeight(with: .dividerHeight))
                    }

                    MainTabView(selected: $selected,
                                value: value)
                    .frame(width: tabItemWidth(for: fixedWindowSize.width))

                    if value != tabItems.last { Spacer(minLength: 0) }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: fixedWindowSize.proportionalHeight(with: isSmallSize ? .tabBarSmallHeight : .tabBarHeight),
               alignment: .bottom)
    }

    // MARK: - Private functions
    private func tabItemWidth(for sizeWidth: CGFloat) -> CGFloat {
        sizeWidth / tabItemsCount
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let tabBarHeight: CGFloat = 140
    static let tabBarSmallHeight: CGFloat = 80
    static let lineHeight: CGFloat = 16
    static let dividerHeight: CGFloat = 60
}

// MARK: - View Previews
struct MainTabbarView_Previews: PreviewProvider {
    @State private static var selected: MainTabItem = .home
    private static var tabItems = MainTabItem.allCases

    @State private static var selectedDocument: DocumentTabItem = .cover
    private static var tabItemsDocument = DocumentTabItem.allCases

    @State private static var selectedTyres: TyresElectionTabItem = .first
    private static var tabItemsTyres: [TyresElectionTabItem] = TyresElectionTabItem.allCases

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(spacing: 40) {
                    Spacer()
                    MainTabbarView(tabItems: tabItemsTyres,
                                   selected: $selectedTyres)

                    MainTabbarView(tabItems: tabItemsDocument,
                                   selected: $selectedDocument)

                    MainTabbarView(tabItems: tabItems,
                                   selected: $selected)
                }
                .background(Color.colorBackgroundGrayLight)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
