import SwiftUI

enum TyresElectionTabItem: TabBarItemProtocol {
    case first
    case second

    var description: String {
        switch self {
            case .first: return .first.uppercased()
            case .second: return .second.uppercased()
        }
    }

    var icon: Image? {
        return nil
    }

    var election: Int {
        switch self {
            case .first: return 1
            case .second: return 2
        }
    }
}

struct TyresElectionsView: View {
    var tyreElection: TyresElectionViewData
    var isEditing: Bool

    // MARK: Private Properties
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

    init(
        tyreElection: TyresElectionViewData,
        isEditing: Bool
    ) {
        self.isEditing = isEditing
        self.tyreElection = tyreElection
    }

    var body: some View {
        VStack(spacing: 0) {
            TyresElectionView(
                tyresElection: tyreElection,
                isEditing: isEditing
            )
        }
    }

    private func tyresTextField(text: Binding<String>) -> some View {
        TextField(String.tyres, text: text)
            .font(.bold14)
            .foregroundColor(.colorTextTabbar)
            .textFieldStyle(RoundedBorderTextFieldStyle())
            .disabled(!isEditing)
            .frame(width: fixedWindowSize.proportionalWidth(with: 192),
                   height: fixedWindowSize.proportionalHeight(with: 72))
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let tabHeight: CGFloat = 80
    static let tabPadding: CGFloat = 20
}

struct TyresElectionsView_Previews: PreviewProvider {
    static var previews: some View {
        TyresElectionsView(
            tyreElection: stageInfoTyresElections.first!,
            isEditing: true
        )
    }
}
