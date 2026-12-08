// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

// MARK: - View data model
struct ActiveDocumentViewData {
    var id: UUID
    var url: URL
    var title: String
    var typle: FileType?
    var numPage: Int?

}

// MARK: - View style
struct CellActiveDocumentViewStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled

    private var mainWindowSize: CGSize {
        UIScreen.main.bounds.size
    }
    
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .frame(height: mainWindowSize.proportionalHeight(with: .heightSize))
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .background(isEnabled ? Color.white : Color.white)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

struct CellActiveDocumentView: View {
    // MARK: - Private properties
    var isContextMenuAvailable: Bool = true

    @Binding private var isLoading: Bool
    private var data: ActiveDocumentViewData
    private var action: () -> Void
    private var actionRemove: (URL) -> Void

    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .medium14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .medium16
            case iPadSizes.big.rawValue...:
                return .medium18
            default:
                return .medium16
        }
    }

    // MARK: - Initializers
    init(data: ActiveDocumentViewData,
         isLoading: Binding<Bool> = .constant(false),
         action: @escaping () -> Void,
         actionRemove: @escaping (URL) -> Void) {
        self.data = data
        self.action = action
        self.actionRemove = actionRemove
        self._isLoading = isLoading
    }
    
    // MARK: - View body
    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            contentView
        }
    }

    // MARK: - Private views
    private var contentView: some View {
        Button(action: {
            if !isLoading {
                dismissKeyboard()
                action()
            }
        }, label: {
            Text(data.title)
            .font(titleFont)
            .foregroundColor(.colorPrimary)
            .padding(.horizontal,
                     fixedWindowSize.proportionalWidth(with: .itemPadding))
        })
        .buttonStyle(CellActiveDocumentViewStyle())
        .contextMenu {
            if isContextMenuAvailable {
                Button(action: {
                    actionRemove(data.url)
                }, label: {
                    Text(String.remove)
                        .font(.medium16)
                        .foregroundColor(Color.colorRed)
                })
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 50
    static let itemPadding: CGFloat = 20
    static let iconHeight: CGFloat = 40
}

// MARK: - View previews
struct CellActiveDocumentView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                ZStack {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 16) {
                            CellActiveDocumentView(data: ActiveDocumentViewData(
                                id: UUID(),
                                url: URL(fileURLWithPath: ""),
                                title: "2023 | ERC | R.FAFE LA GELGUEIRA - SS. 2/6 SANTA QUITERIA - 23.250 km")) {
                                print("Action button pressed!")
                            } actionRemove: {_ in

                            }

                            CellActiveDocumentView(data: ActiveDocumentViewData(
                                id: UUID(),
                                url: URL(fileURLWithPath: ""),
                                title: "2023 | ERC | R.FAFE LA GELGUEIRA - SS. 2/6 SANTA QUITERIA - 23.250 km")) {
                                print("Action button pressed!")
                            } actionRemove: {_ in

                            }

                            CellActiveDocumentView(data: ActiveDocumentViewData(
                                id: UUID(),
                                url: URL(fileURLWithPath: ""),
                                title: "2023 | ERC | R.FAFE LA GELGUEIRA - SS. 2/6 SANTA QUITERIA - 23.250 km")) {
                                print("Action button pressed!")
                            } actionRemove: {_ in

                            }

                            CellActiveDocumentView(data: ActiveDocumentViewData(
                                id: UUID(),
                                url: URL(fileURLWithPath: ""),
                                title: "2023 | ERC | R.FAFE LA GELGUEIRA - SS. 2/6 SANTA QUITERIA - 23.250 km")) {
                                print("Action button pressed!")
                            } actionRemove: {_ in

                            }
                        }
                    }
                }
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
