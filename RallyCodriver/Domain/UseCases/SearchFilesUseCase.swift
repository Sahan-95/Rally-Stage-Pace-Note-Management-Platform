// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol SearchFilesUseCaseProtocol {
    func searchInRootFolder(_ query: String) async -> [any ArchiveProtocol]?
    func searchInPersonalFolder(_ query: String) async -> [any ArchiveProtocol]?
}

final class SearchFilesUseCase: SearchFilesUseCaseProtocol {
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol
    @Injected private var archivesRepository: ArchivesRepositoryProtocol
    @Injected private var getArchiveNavigationStackUseCase: GetArchiveNavigationStackUseCaseProtocol
    @Injected private var jsonDecoder: JSONDecoderProtocol
    
    @MainActor private var cloudManager = CloudManager.shared
    
    func searchInRootFolder(_ query: String) async -> [any ArchiveProtocol]? {
        let rootFolder = await baseFileRepository.searchInRootFiles(query, in: nil)
        
        var archives: [any ArchiveProtocol] = []
        for item in rootFolder ?? [] {
            if let archive = await map(url: item) as? (any ArchiveProtocol) {
                archives.append(archive)
            }
        }
        
        return sorted(archives)
    }

    func searchInPersonalFolder(_ query: String) async -> [any ArchiveProtocol]? {
        let rootFolder = await baseFileRepository.searchInPersonalDocsFiles(query, in: nil)
        
        var archives: [any ArchiveProtocol] = []
        for item in rootFolder ?? [] {
            if let archive = await map(url: item) as? (any ArchiveProtocol) {
                archives.append(archive)
            }
        }
        
        return sorted(archives)
    }

    // MARK: - Private functions
    private func sorted(_ archives: [any ArchiveProtocol]?) -> [any ArchiveProtocol] {
        archives?.sorted { lhs, rhs in
            if lhs.type != rhs.type {
                return lhs.type < rhs.type
            }

            return lhs.nameWithoutExtension.alphanumericCompare(rhs.nameWithoutExtension) == .orderedAscending
        } ?? []
    }

    private func map(url: URL) async -> (any ArchiveProtocol)? {
        let updatedURL = getArchiveNavigationStackUseCase.updatedFullNavigationStackURL(for: url)
        let archiveType: ArchiveType = archivesRepository.isDirectory(updatedURL) ? .folder : .file

        switch archiveType {
            case .file: return await mapToFile(url: updatedURL,
                                               archiveType: archiveType)
            case .folder: return nil
        }
    }

    private func mapToFile(url: URL, archiveType: ArchiveType) async -> FileData {
        let filetype: FileType = mapFileType(url: url)
        if (filetype == .rc) {
            do {
                let relativePath = try await cloudManager.relativeCloudPath(url)
                let data = try await cloudManager.load(at: relativePath)
                let absoluteURL = try await cloudManager.absoluteCloudPath(url)
                
                //let data = try Data(contentsOf: url)
                let document = try jsonDecoder.decode(DocumentData.self, from: data)
                let stagenum = document.stageData.coverData?.stageRuns.compactMap {
                    $0.num
                }.joined(separator: "/") ?? ""
                
                if (!stagenum.isEmpty) {
                    return FileData(creationDate: absoluteURL.creationDate,
                                    modificationDate: absoluteURL.modificationDate,
                                    name: absoluteURL.lastPathComponent,
                                    stageNum: stagenum,
                                    url: absoluteURL,
                                    type: archiveType,
                                    fileType: mapFileType(url: absoluteURL))
                }
                else {
                    return FileData(creationDate: absoluteURL.creationDate,
                                    modificationDate: absoluteURL.modificationDate,
                                    name: absoluteURL.lastPathComponent,
                                    url: absoluteURL,
                                    type: archiveType,
                                    fileType: mapFileType(url: absoluteURL))
                }
                
            } catch {
            }
        }
        
        return FileData(creationDate: url.creationDate,
                        modificationDate: url.modificationDate,
                        name: url.lastPathComponent,
                        url: url,
                        type: archiveType,
                        fileType: mapFileType(url: url))
    }

    private func mapFileType(url: URL) -> FileType {
        FileType(rawValue: url.pathExtension)
    }
}
