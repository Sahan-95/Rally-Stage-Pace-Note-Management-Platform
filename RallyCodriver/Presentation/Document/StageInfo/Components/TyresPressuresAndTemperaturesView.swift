import SwiftUI

struct TyresPressuresAndTemperaturesView: View {
    var tyrePressureAndTemperature: TyresPressureAndTemperatureViewData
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
        tyrePressureAndTemperature: TyresPressureAndTemperatureViewData,
        isEditing: Bool
    ) {
        self.isEditing = isEditing
        self.tyrePressureAndTemperature = tyrePressureAndTemperature
    }

    var body: some View {
        VStack(spacing: 0) {
            TyresPressureAndTemperatureView(
                tyresPressureAndTemperature: tyrePressureAndTemperature,
                isEditing: isEditing
            )
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let tabHeight: CGFloat = 80
    static let tabPadding: CGFloat = 20
}

struct TyresPressuresAndTemperaturesView_Previews: PreviewProvider {
    static var previews: some View {
        TyresPressuresAndTemperaturesView(
            tyrePressureAndTemperature: stageInfoTyresPressuresAndTemperatures,
            isEditing: true
        )
    }
}
