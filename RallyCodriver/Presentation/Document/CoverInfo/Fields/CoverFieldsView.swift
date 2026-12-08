// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

struct CoverFieldsView: View {
    // MARK: - View objects
    @ObservedObject var state: DocumentState
    
    // MARK: - View body
    var body: some View {
        VStack() {
            HStack {
                TextFieldView(
                    text: $state.year,
                    placeholder: .fieldCoverYear.capitalized,
                    isFieldEnabled: false,
                    textAlignment: .center
                )
                .frame(maxWidth: fixedWindowSize.proportionalWidth(with: .fieldYearWidth))
        
                TextFieldView(
                    text: $state.championship,
                    placeholder: .fieldCoverChampionship.capitalized,
                    fieldDescription: .fieldCoverChampionship.uppercased(),
                    isFieldEnabled: false
                )
                .frame(maxWidth: fixedWindowSize.proportionalWidth(with: .fieldChampionshipWidth))

                TextFieldView(
                    text: $state.rally,
                    placeholder: .fieldCoverRally.capitalized,
                    fieldDescription: .fieldCoverRally.uppercased(),
                    isFieldEnabled: false
                )
            }
            
            HStack {
                TextFieldView(
                    text: $state.stageName,
                    placeholder: .fieldCoverDocumentName.capitalized,
                    fieldDescription: .fieldCoverDocumentName.uppercased(),
                    fieldError: state.stageNameError,
                    charactersLimit: Constants.charactersDocumentNameLimit
                )

                TextFieldView(
                    text: $state.distance,
                    placeholder: state.distanceUnitType.rawValue.lowercased(),
                    fieldDescription: state.distanceUnitType.rawValue.uppercased(),
                    isFieldMandatory: true,
                    inputType: .numbersAndPunctuation,
                    fieldError: state.distanceError,
                    charactersLimit: Constants.charactersDistanceLimit
                )
                .frame(maxWidth: fixedWindowSize.proportionalWidth(with: .fieldDistanceWidth))
            }
            
            HStack {
                TextFieldView(
                    text: $state.driverName,
                    placeholder: .fieldCoverDriver.capitalized,
                    fieldDescription: .fieldCoverDriver.uppercased(),
                    inputType: .namePhonePad,
                    charactersLimit: Constants.charactersDriverLimit
                )
                
                TextFieldView(
                    text: $state.carName,
                    placeholder: .fieldCoverCar.capitalized,
                    fieldDescription: .fieldCoverCar.uppercased(),
                    inputType: .namePhonePad,
                    charactersLimit: Constants.charactersCarLimit
                )
                .frame(maxWidth: fixedWindowSize.proportionalWidth(with: fixedWindowSize.width / .fieldCarNamePercentWidth))
            }
        }
    }
}

// MARK: - Private extension CGFloat
private extension CGFloat {
    static let fieldYearWidth: CGFloat = 180
    static let fieldChampionshipWidth: CGFloat = 480
    static let fieldDistanceWidth: CGFloat = 280
    static let fieldCarNamePercentWidth: CGFloat = 1.4
}

// MARK: - View previews
struct CoverFieldsView_Previews: PreviewProvider {
    static var previews: some View {
        ForEach(PreviewDeviceName.all, id: \.self) { deviceName in
            GeometryReader { geometryProxy in
                VStack(alignment: .leading) {
                    CoverFieldsView(state: documentState)
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
            }
            .previewDevice(PreviewDevice(rawValue: deviceName))
            .previewDisplayName(deviceName)
        }
    }
}
