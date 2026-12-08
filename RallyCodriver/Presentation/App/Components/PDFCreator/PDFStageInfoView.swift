// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import NavigationStack

struct PDFStageInfoView: View {
    @Injected private var getStageInfoDefaultsUseCase: GetStageInfoDefaultsUseCaseProtocol
    
    // MARK: - View objects
    var stageInfoData: StageInfoData

    // MARK: - View body
    var body: some View {
        VStack(alignment: .center) {
            HStack {
                PDFStageInfoDescriptionView(description: stageInfoData.description)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)

                PDFStageInfoRatingsView(ratings: map(ratings: stageInfoData.ratings))
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
            }

            HStack {
                let tyresElections = map(tyresElections: stageInfoData.tyresElections)
                if let firstTyresElection = tyresElections.first {
                    PDFStageInfoTyresElectionView(
                        title: .tyresElection,
                        tyresElection: firstTyresElection
                    )
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity)
                }

                let tyresPressureAndTemperature = map(tyresPressuresAndTemperatures: stageInfoData.tyresPressuresAndTemperatures ?? getStageInfoDefaultsUseCase.stageInfoTyresPressuresAndTemperatures)
                if let firstTyresPressureAndTemperature = tyresPressureAndTemperature.first {
                    PDFStageInfoTyresPressureAndTemperatureView(
                        title: .tyresPressuresTemperature,
                        tyresPressureAndTemperature: firstTyresPressureAndTemperature
                    )
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .top)
    }

    private func map(tyresElections data: [TyresElection]) -> [TyresElectionViewData] {
        data.map {
            map(tyresElection: $0)
        }.sorted {
            $0.election < $1.election
        }
    }

    private func map(tyresElection data: TyresElection) -> TyresElectionViewData {
        .init(election: data.election,
              avLeft: data.avLeft,
              avRight: data.avRight,
              arLeft: data.arLeft,
              arRight: data.arRight,
              spareLeft: data.spareLeft,
              spareRight: data.spareRight)
    }
    
    private func map(tyresPressuresAndTemperatures data: [TyresPressureAndTemperature]) -> [TyresPressureAndTemperatureViewData] {
        data.map {
            map(tyresPressureAndTemperature: $0)
        }.sorted {
            $0.election < $1.election
        }
    }
    
    private func map(tyresPressureAndTemperature data: TyresPressureAndTemperature) -> TyresPressureAndTemperatureViewData {
        .init(election: data.election,
              avLeft: data.avLeft,
              avRight: data.avRight,
              arLeft: data.arLeft,
              arRight: data.arRight)
    }

    private func map(ratings data: [Rating]) -> [RatingViewData] {
        data.map {
            map(rating: $0)
        }
    }

    private func map(rating data: Rating) -> RatingViewData {
        .init(
            key: data.key,
            value: data.value,
            isDefault: data.isDefault
        )
    }
}

struct PDFStageInfoView_Previews: PreviewProvider {
    static var previews: some View {
        PDFStageInfoView(
            stageInfoData: .init(
                description: "Some stage description",
                ratings: [],
                tyresElections: [],
                tyresPressuresAndTemperatures: []
            )
        )
    }
}
