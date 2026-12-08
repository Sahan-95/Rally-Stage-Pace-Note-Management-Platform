// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol GetStageInfoDefaultsUseCaseProtocol {
    var stageInfoRatings: [Rating] { get }
    var stageInfoTyresElections: [TyresElection] { get }
    var stageInfoTyresPressuresAndTemperatures: [TyresPressureAndTemperature] { get }
}

final class GetStageInfoDefaultsUseCase: GetStageInfoDefaultsUseCaseProtocol {
    var stageInfoRatings: [Rating] {
        [
            .init(isDefault: true, key: .stageInfoRatingGrip, value: ""),
            .init(isDefault: true, key: .stageInfoRatingGravel, value: ""),
            .init(isDefault: true, key: .stageInfoRatingBumpiness, value: ""),
            .init(isDefault: true, key: .stageInfoRatingWidth, value: ""),
            .init(isDefault: true, key: .stageInfoRatingSpeed, value: ""),
            .init(isDefault: true, key: .stageInfoRatingCuts, value: ""),
            .init(isDefault: true, key: .stageInfoRatingPuncture, value: ""),
            .init(isDefault: true, key: .stageInfoRatingDirtiness, value: ""),
            .init(key: "", value: ""),
            .init(key: "", value: ""),
            .init(key: "", value: ""),
            .init(key: "", value: ""),
            .init(key: "", value: "")
        ]
    }

    var stageInfoTyresElections: [TyresElection] {
        [
            .init(election: 1,
                  avLeft: "",
                  avRight: "",
                  arLeft: "",
                  arRight: "",
                  spareLeft: "",
                  spareRight: ""),
            .init(election: 2,
                  avLeft: "",
                  avRight: "",
                  arLeft: "",
                  arRight: "",
                  spareLeft: "",
                  spareRight: "")
        ]
    }
    
    var stageInfoTyresPressuresAndTemperatures: [TyresPressureAndTemperature] {
        [
            .init(election: 1,
                  avLeft: "",
                  avRight: "",
                  arLeft: "",
                  arRight: "")
        ]
    }
}

