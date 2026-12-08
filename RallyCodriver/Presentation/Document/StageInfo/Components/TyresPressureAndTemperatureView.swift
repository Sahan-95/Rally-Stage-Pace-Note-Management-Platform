import SwiftUI

class TyresPressureAndTemperatureViewData: ObservableObject {
    var election: Int

    @Published var avLeft: String = ""
    @Published var avRight: String = ""
    @Published var arLeft: String = ""
    @Published var arRight: String = ""

    init(election: Int, avLeft: String, avRight: String, arLeft: String, arRight: String) {
        self.election = election
        self.avLeft = avLeft
        self.avRight = avRight
        self.arLeft = arLeft
        self.arRight = arRight
    }
}

struct TyresPressureAndTemperatureView: View {
    @ObservedObject var tyresPressureAndTemperature: TyresPressureAndTemperatureViewData
    var isEditing: Bool

    var body: some View {
        VStack {
            VStack(spacing: 0) {
                Text(String.tyresAv)
                    .font(.bold18)
                    .foregroundColor(.colorTextTabbar)

                HStack(spacing: 0) {
                    tyresTextEditor(text: $tyresPressureAndTemperature.avLeft)
                    
                    Rectangle()
                        .frame(height: fixedWindowSize.proportionalHeight(with: 16))
                        .foregroundColor(.colorTextTabbar)
                    
                    tyresTextEditor(text: $tyresPressureAndTemperature.avRight)
                }
                
                Rectangle()
                    .frame(width: fixedWindowSize.proportionalWidth(with: 16))
                    .foregroundColor(.colorTextTabbar)
                    .padding(.vertical, fixedWindowSize.proportionalHeight(with: -86))

                HStack(spacing: 0) {
                    tyresTextEditor(text: $tyresPressureAndTemperature.arLeft)
                    
                    Rectangle()
                        .frame(height: fixedWindowSize.proportionalHeight(with: 16))
                        .foregroundColor(.colorTextTabbar)
                    
                    tyresTextEditor(text: $tyresPressureAndTemperature.arRight)
                }

                Text(String.tyresAr)
                    .font(.bold18)
                    .foregroundColor(.colorTextTabbar)
            }
            .padding(.vertical)
            .padding(.horizontal, 40)
        }
    }

    private func tyresTextEditor(text: Binding<String>) -> some View {
        ZStack(alignment: .topLeading) {
            Color.white
            TextEditor(text: text)
                .font(.bold16)
                .foregroundColor(.colorTextTabbar)
                .disabled(!isEditing)
                .padding(.all, 4)
                .frame(height: .infinity)

            if text.wrappedValue.isEmpty {
                HStack(alignment: .center) {
                    Text(String.tyresPressuresTemperaturePlaceholder)
                        .font(.regular14)
                        .foregroundColor(.colorTextTabbar.opacity(0.5))
                        .padding(.horizontal)
                        .padding(.vertical, 14)
                        .allowsHitTesting(false)
                }
                .frame(height: fixedWindowSize.proportionalHeight(with: 170))
            }
        }
        .frame(width: fixedWindowSize.proportionalWidth(with: 192),
               height: fixedWindowSize.proportionalHeight(with: 170),
               alignment: .center)
        .cornerRadius(.cornerRadius, corners: [.allCorners])
        .overlay(
            content: {
                RoundedRectangle(cornerRadius: .cornerRadius)
                    .stroke(Color.grayDark, lineWidth: .borderWidth)
            }
        )
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let cornerRadius: CGFloat = 8
    static let borderWidth: CGFloat = 0.5
}

struct TyresPressureAndTemperatureView_Previews: PreviewProvider {
    static var previews: some View {
        TyresPressureAndTemperatureView(
                tyresPressureAndTemperature: .init(election: 1,
                                                   avLeft: "",
                                                   avRight: "",
                                                   arLeft: "",
                                                   arRight: ""),
                isEditing: true
        )
    }
}
