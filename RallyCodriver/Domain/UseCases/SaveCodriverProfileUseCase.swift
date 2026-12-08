// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol SaveCodriverProfileUseCaseProtocol {
    func save(_ codriverData: CodriverProfileData?) async
    func loadCodriverProfile() async -> CodriverProfileData?
}

final class SaveCodriverProfileUseCase: SaveCodriverProfileUseCaseProtocol {
    @Injected private var userDefaultsProvider: UserDefaultsProviderProtocol

    func save(_ codriverData: CodriverProfileData?) async {
        userDefaultsProvider.set(codriverData,
                                 for: .codriverProfile)
    }
    
    func loadCodriverProfile() async -> CodriverProfileData? {
        userDefaultsProvider.get(for: .codriverProfile)
    }
}
