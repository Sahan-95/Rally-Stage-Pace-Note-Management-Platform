// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum DeleteTrashError: Error {
    case fileAlreadyExists
    case errorLoadingData
    case encodingDecodingError
    case fileNotFound
    case otherError(Error)
}

protocol DeleteTrashUseCaseProtocol {
    func deleteAll() async
    @discardableResult func delete(by url: URL) -> Result<Bool, DeleteTrashError>
    @discardableResult func delete(_ archive: TrashArchive) async -> Result<Bool, DeleteTrashError>
    func cleanTrashIfNeeded() async
}

final class DeleteTrashUseCase: DeleteTrashUseCaseProtocol {
    @Injected private var getTrashArchivesUseCase: GetTrashArchivesUseCaseProtocol
    @Injected private var deleteArchiveUseCase: DeleteArchiveUseCaseProtocol
    @Injected private var createSettingsTrashUseCase: CreateSettingsTrashUseCaseProtocol
    @Injected private var userDefaultsProvider: UserDefaultsProviderProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol

    func deleteAll() async {
        guard let url = getTrashArchivesUseCase.getTrashFolder() else { return }

        userDefaultsProvider.removeValue(for: UserDefaultsKey.trashArchives)
        let _ = await deleteArchiveUseCase.deleteAll(url: url)
        await createSettingsTrashUseCase.createTrashFolder()
    }

    @discardableResult
    func delete(by url: URL) -> Result<Bool, DeleteTrashError> {
        if var decodedArray: [TrashArchive] = userDefaultsProvider.get(for: .trashArchives) {
            if let index = decodedArray.firstIndex(where: {
                $0.trashUrl.lastPathComponent.caseInsensitiveCompare(url.lastPathComponent) == .orderedSame &&
                getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: $0.trashUrl).deletingLastPathComponent() == getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: url).deletingLastPathComponent()
            }) {
                decodedArray.remove(at: index)
                userDefaultsProvider.set(decodedArray, for: .trashArchives)
                return .success(true)
            } else {
                return .failure(.fileNotFound)
            }
        } else {
            return .failure(.errorLoadingData)
        }
    }

    @discardableResult
    func delete(_ archive: TrashArchive) async -> Result<Bool, DeleteTrashError> {
        if case .success(let result) = delete(by: archive.trashUrl), result {
            return .success(await deleteArchiveUseCase.deleteAll(url: archive.trashUrl))
        } else {
            return .failure(.fileNotFound)
        }
    }

    func cleanTrashIfNeeded() async {
        if let trashArchives: [TrashArchive] = userDefaultsProvider.get(for: .trashArchives) {
            for trashArchive in trashArchives {
                await cleanTrashAfter(days: Constants.trashDaysToDelete,
                                      for: trashArchive)
            }
        } 
    }

    private func cleanTrashAfter(days: Int, for trashArchive: TrashArchive) async {
        guard let trashArchiveDate = trashArchive.dateDeleted.toDate(),
              trashArchiveDate.isEarlier(than: .now, byDays: days) == true else {
            return
        }

        await delete(trashArchive)
    }
}
