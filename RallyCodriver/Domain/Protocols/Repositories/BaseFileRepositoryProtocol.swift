// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol BaseFileRepositoryProtocol {
    var rootFolderURL: URL { get }
    var rootCodriverFolderURL: URL { get }
    var rootPersonalDocumentFolderURL: URL { get }

    func create(_ folderName: String?, at url: URL?) async throws -> URL?   // ############
    func createPersonal(_ folderName: String?, at url: URL?) async throws -> URL?   // ############
    func delete(_ url: URL) async throws -> Bool
    func isDirectory(_ url: URL) -> Bool   // ############
    func loadFolder(_ url: URL, withSubdirectories: Bool) async throws -> [URL]?   // ############
    func loadFolderWithHidden(_ url: URL) async throws -> [URL]?   // ############
    func searchInRootFiles(_ query: String, in folder: String?) async -> [URL]?   // ############
    func searchInPersonalDocsFiles(_ query: String, in folder: String?) async -> [URL]?   // ############
    func rename(from sourceURL: URL, to newName: String) async throws -> String   // ############
    func copy(from sourceURL: URL, to destinationURL: URL, addingDuplicates: Bool, overwrite: Bool) async throws -> Bool  // ############
    func move(from sourceURL: URL, to destinationURL: URL, overwrite: Bool) async throws -> Bool  // ############
    
    func copy(local sourceURL: URL, to destinationURL: URL) async throws -> Bool
}
