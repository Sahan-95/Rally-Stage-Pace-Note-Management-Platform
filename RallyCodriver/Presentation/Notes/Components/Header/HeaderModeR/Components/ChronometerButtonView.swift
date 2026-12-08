// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

enum ChronometerMode {
    case automatic
    case manual

    var title: String {
        switch self {
            case .automatic: return String.automatic
            case .manual: return String.manual
        }
    }

    var color: Color {
        switch self {
            case .automatic: return Color.colorPrimary
            case .manual: return Color.colorTextPrimary
        }
    }

    var nextState: ChronometerMode {
        switch self {
            case .automatic: return .manual
            case .manual: return .automatic
        }
    }
}

enum ChronometerState {
    case initial
    case started
    case stopped

    var title: String {
        switch self {
            case .initial: return String.start
            case .started: return String.stop
            case .stopped: return String.reset
        }
    }

    var color: Color {
        switch self {
            case .initial: return Color.colorGreen
            case .started: return Color.colorRed
            case .stopped: return Color.colorBlue
        }
    }

    var nextState: ChronometerState {
        switch self {
            case .initial: return .started
            case .started: return .stopped
            case .stopped: return .initial
        }
    }
}

struct ChronometerButtonView: View {
    // MARK: - Public properties
    var state: Binding<ChronometerState>
    var onPressed: () -> Void

    // MARK: - Private properties
    private var titleFont: Font {
        switch fixedWindowSize.principalSize {
            case ...iPadSizes.small.rawValue:
                return .bold10
            case iPadSizes.small.rawValue..<iPadSizes.big.rawValue:
                return .bold12
            case iPadSizes.big.rawValue...:
                return .bold14
            default:
                return .bold12
        }
    }

    // MARK: - View body
    var body: some View {
        Button(action: {
            onPressed()
        }, label: {
            ZStack(alignment: .center) {
                Image.iconChrono
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(.white)
                    .padding(.vertical, .paddingIcon)
                Text(state.wrappedValue.title.uppercased())
                    .font(titleFont)
                    .foregroundColor(.white)
                    .padding(.top, .paddingTitle)
            }
            .frame(minWidth: fixedWindowSize.proportionalWidth(with: .widthSize))
            .background(state.wrappedValue.color)
            .cornerRadius(.cornerRadius)
        })
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let widthSize: CGFloat = 184
    static let cornerRadius: CGFloat = 8
    static let paddingIcon: CGFloat = 4
    static let paddingTitle: CGFloat = 12
}

struct ChronometerButtonView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(alignment: .center, spacing: 60) {
            ChronometerButtonView(
                state: .constant(.initial)
            ) {

            }

            ChronometerButtonView(
                state: .constant(.started)
            ) {

            }

            ChronometerButtonView(
                state: .constant(.stopped)
            ) {

            }
        }
        .frame(maxWidth: .infinity,
               alignment: .center)
        .background(Color.grayMediumDark)
    }
}
