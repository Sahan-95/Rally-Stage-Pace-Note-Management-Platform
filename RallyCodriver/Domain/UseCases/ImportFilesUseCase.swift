// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol ImportFilesUseCaseProtocol {
    func importFiles(_ urls: [URL], to destination: URL) async -> Bool
}

final class ImportFilesUseCase: ImportFilesUseCaseProtocol {
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol

    func importFiles(_ urls: [URL], to destination: URL) async -> Bool {
        var copyResult: Bool = true
        for url in urls {
            do {
                let result = try await baseFileRepository.copy(from: url, to: destination, addingDuplicates: true, overwrite: false)
                copyResult = copyResult && result
            } catch let error {
                print("ImportFilesUseCase error: \(error)")
                copyResult = false
            }
        }

        return copyResult
    }
}
