// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct MainTabView<T: TabBarItemProtocol>: View {
    // MARK: - View objects

    // MARK: - Public properties
    @Binding var selected: T
    var value: T

    // MARK: - Private properties
    private var foregroundTabColor: Color {
        selected == value ? .white : .colorTextTabbar
    }

    private var backgroundTabColor: Color {
        selected == value ? .colorTextSecondary : .clear
    }

    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold12
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold14
            case iPadSizes.big.rawValue...:
                return .bold16
            default:
                return .bold14
        }
    }

    private var bigTitleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold16
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold20
            case iPadSizes.big.rawValue...:
                return .bold26
            default:
                return .bold20
        }
    }


    // MARK: - View Body
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut) {
                selected = value
            }
        }, label: {
            VStack(alignment: .center,
                   spacing: fixedWindowSize.proportionalHeight(with: .tabPadding)) {
                if let icon = value.icon {
                    icon
                        .resizable()
                        .renderingMode(.template)
                        .aspectRatio(contentMode: .fit)
                        .foregroundColor(foregroundTabColor)
                        .frame(height: fixedWindowSize.proportionalHeight(with: .iconHeight))
                }

                Text(value.description)
                    .lineLimit(1)
                    .font(value.icon == nil ? bigTitleFont : titleFont)
                    .foregroundColor(foregroundTabColor)
            }
            .padding(.vertical, fixedWindowSize.proportionalHeight(with: .tabPadding))
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
            .background(backgroundTabColor)
        })
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let iconHeight: CGFloat = 56
    static let tabPadding: CGFloat = 20
}

// MARK: - View Previews
struct MainTabView_Previews: PreviewProvider {
    @State private static var selected = MainTabItem.home
    private static var tabItem = MainTabItem.home
    static let tabHeight: CGFloat = 156

    @State private static var selectedDocument = DocumentTabItem.cover
    private static var tabItemDocument = DocumentTabItem.cover

    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(spacing: 40) {
                    Spacer()
                    MainTabView(selected: $selectedDocument,
                                value: tabItemDocument)
                    .frame(height: geometryProxy.size.proportionalHeight(with: tabHeight))

                    MainTabView(selected: $selected,
                                value: tabItem)
                    .frame(height: geometryProxy.size.proportionalHeight(with: tabHeight))
                }
                .frame(maxWidth: .infinity)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
