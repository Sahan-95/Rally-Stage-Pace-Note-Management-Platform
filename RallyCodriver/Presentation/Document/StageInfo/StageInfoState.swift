// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum StageInfoType: Codable {
    case description
    case ratings
    case tyresElection
    case tyresPressuresAndTemperature

    var title: String {
        switch self {
            case .description:
                return .stageInfoDescription
            case .ratings:
                return .ratings
            case .tyresElection:
                return .tyresElection
            case .tyresPressuresAndTemperature:
                return .tyresPressuresTemperature
        }
    }
}

@MainActor
final class StageInfoState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var getDocumentDataUseCase: GetDocumentDataUseCaseProtocol
    @Injected private var getStageInfoDefaultsUseCase: GetStageInfoDefaultsUseCaseProtocol

    // MARK: - Published properties
    @Published var stageDescription: String = ""
    var stageRatings: [RatingViewData] = []
    var stageTyresElections: [TyresElectionViewData] = []
    var stageTyresPressuresAndTemperatures: [TyresPressureAndTemperatureViewData] = []
    var stageAudioFiles: [AudioFile] = []

    // MARK: - Private properties
    private var stageInfo: StageInfoData
    private var documentTyresElections: [TyresElection] = []
    private var documentTyresPressuresAndTemperatures: [TyresPressureAndTemperature] = []
    private var documentRatings: [Rating] = []


    // MARK: - Initialize
    init(stageInfo: StageInfoData?) {
        self.stageInfo = stageInfo ?? .init(ratings: [], tyresElections: [], tyresPressuresAndTemperatures: [], audioFiles: [])
        stageDescription = self.stageInfo.description ?? ""

        initTyresElections(stageInfo?.tyresElections ?? [])
        initRatings(stageInfo?.ratings ?? [])
        initTyresPressuresAndTemperatures(stageInfo?.tyresPressuresAndTemperatures ?? [])
    }

    func stageRatingsUpdated() -> [Rating] {
        map(ratings: stageRatings)
    }

    func stageTyresElectionsUpdated() -> [TyresElection] {
        map(tyresElections: stageTyresElections)
    }
    
    func stageTyresPressuresAndTemperaturesUpdated() -> [TyresPressureAndTemperature] {
        map(tyresPressuresAndTemperatures: stageTyresPressuresAndTemperatures)
    }
}

// MARK: - Extension Tyres Elections -
extension StageInfoState {
    private func initTyresElections(_ tyresElection: [TyresElection]) {
        documentTyresElections = tyresElection
        if documentTyresElections.isEmpty {
            documentTyresElections.append(contentsOf: getStageInfoDefaultsUseCase.stageInfoTyresElections)
        }

        stageTyresElections = map(tyresElections: documentTyresElections)
    }

    private func map(tyresElections data: [TyresElection]) -> [TyresElectionViewData] {
        data.map {
            map(tyresElection: $0)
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

    private func map(tyresElections data: [TyresElectionViewData]) -> [TyresElection] {
        data.map {
            map(tyresElection: $0)
        }
    }

    private func map(tyresElection data: TyresElectionViewData) -> TyresElection {
        .init(election: data.election,
              avLeft: data.avLeft,
              avRight: data.avRight,
              arLeft: data.arLeft,
              arRight: data.arRight,
              spareLeft: data.spareLeft,
              spareRight: data.spareRight)
    }
}

// MARK: - Extension Tyres Pressures And Temperatures -
extension StageInfoState {
    private func initTyresPressuresAndTemperatures(_ tyresPressureAndTemperature: [TyresPressureAndTemperature]) {
        documentTyresPressuresAndTemperatures = tyresPressureAndTemperature
        if documentTyresPressuresAndTemperatures.isEmpty {
            documentTyresPressuresAndTemperatures.append(contentsOf: getStageInfoDefaultsUseCase.stageInfoTyresPressuresAndTemperatures)
        }

        stageTyresPressuresAndTemperatures = map(tyresPressuresAndTemperatures: documentTyresPressuresAndTemperatures)
    }

    private func map(tyresPressuresAndTemperatures data: [TyresPressureAndTemperature]) -> [TyresPressureAndTemperatureViewData] {
        data.map {
            map(tyresPressureAndTemperature: $0)
        }
    }

    private func map(tyresPressureAndTemperature data: TyresPressureAndTemperature) -> TyresPressureAndTemperatureViewData {
        .init(election: data.election,
              avLeft: data.avLeft,
              avRight: data.avRight,
              arLeft: data.arLeft,
              arRight: data.arRight)
    }

    private func map(tyresPressuresAndTemperatures data: [TyresPressureAndTemperatureViewData]) -> [TyresPressureAndTemperature] {
        data.map {
            map(tyresPressureAndTemperature: $0)
        }
    }

    private func map(tyresPressureAndTemperature data: TyresPressureAndTemperatureViewData) -> TyresPressureAndTemperature {
        .init(election: data.election,
              avLeft: data.avLeft,
              avRight: data.avRight,
              arLeft: data.arLeft,
              arRight: data.arRight)
    }
}

// MARK: - Extension Ratings -
extension StageInfoState {
    private func initRatings(_ ratings: [Rating]) {
        documentRatings = ratings
        if documentRatings.isEmpty {
            documentRatings.append(contentsOf: getStageInfoDefaultsUseCase.stageInfoRatings)
        }

        stageRatings = map(ratings: documentRatings)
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

    private func map(ratings data: [RatingViewData]) -> [Rating] {
        data.map {
            map(rating: $0)
        }
    }

    private func map(rating data: RatingViewData) -> Rating {
        .init(
            isDefault: data.isDefault,
            key: data.key,
            value: data.value
        )
    }
}
