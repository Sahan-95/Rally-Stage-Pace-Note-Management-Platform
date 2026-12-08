import SwiftUI

class TyresElectionViewData: ObservableObject {
    var election: Int

    @Published var avLeft: String = ""
    @Published var avRight: String = ""
    @Published var arLeft: String = ""
    @Published var arRight: String = ""
    @Published var spareLeft: String = ""
    @Published var spareRight: String = ""

    init(election: Int, avLeft: String, avRight: String, arLeft: String, arRight: String, spareLeft: String, spareRight: String) {
        self.election = election
        self.avLeft = avLeft
        self.avRight = avRight
        self.arLeft = arLeft
        self.arRight = arRight
        self.spareLeft = spareLeft
        self.spareRight = spareRight
    }
}

struct TyresElectionView: View {
    @ObservedObject var tyresElection: TyresElectionViewData
    var isEditing: Bool

    var body: some View {
        VStack {
            VStack(spacing: 0) {
                Text(String.tyresAv)
                    .font(.bold18)
                    .foregroundColor(.colorTextTabbar)

                HStack(spacing: 0) {
                    tyresTextField(text: $tyresElection.avLeft)

                    Rectangle()
                        .frame(height: fixedWindowSize.proportionalHeight(with: 16))
                        .foregroundColor(.colorTextTabbar)

                    tyresTextField(text: $tyresElection.avRight)
                }

                Rectangle()
                    .frame(width: fixedWindowSize.proportionalWidth(with: 16))
                    .foregroundColor(.colorTextTabbar)
                    .padding(.vertical, fixedWindowSize.proportionalHeight(with: -36))

                HStack(spacing: 0) {
                    tyresTextField(text: $tyresElection.arLeft)

                    Rectangle()
                        .frame(height: fixedWindowSize.proportionalHeight(with: 16))
                        .foregroundColor(.colorTextTabbar)

                    tyresTextField(text: $tyresElection.arRight)
                }

                Text(String.tyresAr)
                    .font(.bold18)
                    .foregroundColor(.colorTextTabbar)

                HStack(spacing: 0) {
                    tyresTextField(text: $tyresElection.spareLeft)
                    Spacer()

                    Text(String.tyresSpare)
                        .font(.bold18)
                        .foregroundColor(.colorTextTabbar)

                    Spacer()
                    tyresTextField(text: $tyresElection.spareRight)
                }
            }
            .padding(.vertical)
            .padding(.horizontal, 40)
        }
    }

    private func tyresTextField(text: Binding<String>) -> some View {
        TextField(String.tyres, text: text)
            .font(.bold14)
            .foregroundColor(.colorTextTabbar)
            .textFieldStyle(RoundedBorderTextFieldStyle())
            .textCase(.uppercase)
            .multilineTextAlignment(.center)
            .lineLimit(1)
            .disabled(!isEditing)
            .frame(width: fixedWindowSize.proportionalWidth(with: 192),
                   height: fixedWindowSize.proportionalHeight(with: 72),
                   alignment: .center)
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let tabHeight: CGFloat = 80
}

struct TyresElectionView_Previews: PreviewProvider {
    static var previews: some View {
        TyresElectionView(
                tyresElection: .init(election: 1,
                                     avLeft: "",
                                     avRight: "",
                                     arLeft: "",
                                     arRight: "",
                                     spareLeft: "",
                                     spareRight: ""),
                isEditing: true
        )
    }
}
