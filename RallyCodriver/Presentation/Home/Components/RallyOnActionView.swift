// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct RallyOnActionView: View {
    // MARK: - Public properties
    var rallyOnAction: RallyOnActionData?
    var onRallySelected: ((RallyOnActionData?) -> Void)? = nil
    var onRallyChange: ((RallyOnActionData?) -> Void)? = nil
    var onRallyRemove: ((RallyOnActionData?) -> Void)? = nil

    private var titleEmptyFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold24
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold28
            case iPadSizes.big.rawValue...:
                return .bold36
            default:
                return .bold28
        }
    }

    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold16
            case iPadSizes.big.rawValue...:
                return .bold18
            default:
                return .bold16
        }
    }

    private var titleRallyFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold22
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold26
            case iPadSizes.big.rawValue...:
                return .bold28
            default:
                return .bold26
        }
    }

    private var titleDateFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold14
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold16
            case iPadSizes.big.rawValue...:
                return .bold18
            default:
                return .bold16
        }
    }

    // MARK: - View body
    var body: some View {
        Button(action: {
            onRallySelected?(rallyOnAction)
        }, label: {
            Group {
                if let rallyOnAction {
                    Image.imageRallySticker
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: fixedWindowSize.proportionalHeight(with: .heightSize))
                        .overlay {
                            activeRallyView(rallyOnAction)
                        }
                } else {
                    Image.imageRallyStickerEmpty
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: fixedWindowSize.proportionalHeight(with: .heightSize))
                        .overlay {
                            emptyRallyOnActionView
                        }
                }
            }
        })
        .contextMenu {
            Button(action: {
                onRallyChange?(rallyOnAction)
            }, label: {
                Text(String.change.capitalized)
                    .font(.medium16)
            })

            Button(action: {
                onRallyRemove?(rallyOnAction)
            }, label: {
                Text(String.close.capitalized)
                    .font(.medium16)
            })
        }
    }

    // MARK: - Private views
    private func activeRallyView(_ rallyOnAction: RallyOnActionData) -> some View {
        VStack(alignment: .center, spacing: 0) {
            Text(rallyOnAction.date)
                .font(titleDateFont)
                .foregroundColor(Color.colorTextPrimary)
                .lineLimit(1)      
                .padding(.top, 10)

            Spacer()

            Text(rallyOnAction.rally.uppercased())
                .font(titleRallyFont)
                .foregroundColor(Color.colorPrimary)
                .underline()
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .multilineTextAlignment(.center)
                .padding(.vertical, 4)

            Spacer()

            Text(rallyOnAction.championship.uppercased())
                .font(titleFont)
                .foregroundColor(Color.colorTextPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .multilineTextAlignment(.center)
                .padding(.bottom, 4)
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .center)
        .padding(4)
    }

    private var emptyRallyOnActionView: some View {
        Text(String.titleRallyOnAction)
            .font(titleEmptyFont)
            .foregroundColor(Color.colorPrimary)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(.minimumScaleFactor)
            .padding(.top, .titlePadding)
            .padding(.horizontal, 4)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let heightSize: CGFloat = 238
    static let widthSmallSize: CGFloat = heightSize * 0.6
    static let itemsPadding: CGFloat = 14
    static let titlePadding: CGFloat = 30
    static let minimumScaleFactor: CGFloat = 0.5
}

// MARK: - View previews
struct RallyOnActionView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(alignment: .center, spacing: 80) {
            RallyOnActionView()
                .previewLayout(PreviewLayout.sizeThatFits)

            RallyOnActionView(
                rallyOnAction: RallyOnActionData(
                    date: Date().formattedToYear,
                    championship: "CATALUNYA TERRA",
                    rally: "VIDRERES"
                )
            )
            .previewLayout(PreviewLayout.sizeThatFits)

            RallyOnActionView(
                rallyOnAction: RallyOnActionData(
                    date: Date().formattedToYear,
                    championship: "CPT CATALUNYA TERRA ALTA",
                    rally: "VIDRERES"
                )
            )
            .previewLayout(PreviewLayout.sizeThatFits)

            RallyOnActionView(
                rallyOnAction: RallyOnActionData(
                    date: Date().formattedToYear,
                    championship: "CATALUNYA TERRA",
                    rally: "LAS LAGUNAS NEGRAS ASTURIAS"
                )
            )
            .previewLayout(PreviewLayout.sizeThatFits)

            RallyOnActionView(
                rallyOnAction: RallyOnActionData(
                    date: Date().formattedToYear,
                    championship: "CPT CATALUNYA TERRA ALTA",
                    rally: "LAS LAGUNAS NEGRAS ASTURIAS"
                )
            )
            .previewLayout(PreviewLayout.sizeThatFits)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity)
    }
}
