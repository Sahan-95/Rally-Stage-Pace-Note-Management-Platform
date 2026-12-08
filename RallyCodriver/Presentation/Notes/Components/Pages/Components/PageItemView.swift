// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct PageItemView: View {
    // MARK: - View objects
    @EnvironmentObject var state: NotesState
    
    // MARK: - Public properties
    var pageSize: CGSize
    var pageIndex: Int
    var totalPages: Int
    var backimage: UIImage
    var image: UIImage
    var type: PageItemType = .regular
    var isSelected: Bool = false

    // MARK: Private Properties
    enum PageItemType {
        case multipleSelection
        case rangeSelection
        case regular
    }

    private var pageTitle: String {
        "\(pageIndex + 1) / \(totalPages)"
    }

    private func overlayStrokeColor() -> Color {
        isSelected ? Color.colorPrimary : Color.grayDark
    }

    private var paddingRatio: CGFloat {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return 2.5
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return 2.5
            case iPadSizes.big.rawValue...:
                return 4
            default:
                return 2.5
        }
    }

    // MARK: - View body
    var body: some View {
        VStack {
            ZStack(alignment: .topLeading) {
                Image(uiImage: backimage)
                    .resizable()
                    //.aspectRatio(contentMode: .fill)
                    //.frame(
                    //width: fixedWindowSize.proportionalWidth(with: pageSize.width*0.35),
                    //    height: fixedWindowSize.proportionalHeight(with: pageSize.height*0.3)
                    //)
                    .padding(.bottom, (.padding*paddingRatio)+fixedWindowSize.proportionalHeight(with: .iconHeightSize))
                    //.padding(.trailing, (.padding*3))
                    //.padding(.top, 5)
                    //.background(Color.colorGreen)
                
                pageView(backimage:backimage, image: image)
            }
            .aspectRatio(.aspectRatio, contentMode: .fit)
            .background(Color.white)
            
            Text(pageTitle)
                .font(.bold22)
                .foregroundColor(.colorTextPrimary)
        }
    }
    
    // MARK: Private Views
    private func pageView(backimage: UIImage, image: UIImage) -> some View {
        ZStack(alignment: .bottomTrailing) {
            Image(uiImage: image)
                .resizable()
            
            if type == .regular {
                HStack {
                    Image.iconDots
                        .resizable()
                        .frame(
                            width: fixedWindowSize.proportionalWidth(with: .iconWidthSize),
                            height: fixedWindowSize.proportionalHeight(with: .iconHeightSize)
                        )
                }
                .padding(.all, .padding)
            }
        }
        .overlay(
            content: {
                RoundedRectangle(cornerRadius: .cornerRadius)
                    .stroke(overlayStrokeColor(),
                            lineWidth: .borderWidth)
            }
        )
    }

}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let aspectRatio: CGFloat = 0.75
    static let iconHeightSize: CGFloat = 37
    static let iconWidthSize: CGFloat = 9
    static let padding: CGFloat = 8
    static let cornerRadius: CGFloat = 8
    static let borderWidth: CGFloat = 2
    static let circleIndicatorWidth: CGFloat = 20
    static let circleIndicatorPadding: CGFloat = -10
}

struct PageItemView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                PageItemView(
                    pageSize: CGSizeZero,
                    pageIndex: 1,
                    totalPages: 20,
                    backimage: .init(),
                    image: .init()
                )
            }
            .padding(.all, 100)
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
