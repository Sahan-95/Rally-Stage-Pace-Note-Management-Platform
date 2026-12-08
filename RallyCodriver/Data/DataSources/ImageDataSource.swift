// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI

protocol ImageDataSourceProtocol: AnyObject {
    @discardableResult
    func saveLogoImage(_ image: URL?) async -> URL?

    @discardableResult
    func deleteLogoImage() async -> Bool
}

final class ImageDataSource: ImageDataSourceProtocol {
    @Injected private var baseFileRepository: BaseFileRepositoryProtocol

    @MainActor private var cloudManager = CloudManager.shared
    
    private enum SavedImageFolder {
        static let logos = ".ProfileCodriverLogos"
    }

    private func getLogoImageFolderURL() async throws -> URL {
        let url = baseFileRepository.rootFolderURL.appendingPathComponent(SavedImageFolder.logos)
        return try await cloudManager.absoluteCloudPath(url)
    }
    
    private func getLogoImageURL() async throws -> URL {
        let folderURL = try await getLogoImageFolderURL()
        let imageURL = folderURL.appendingPathComponent("\(Date().timeIntervalSince1970).jpg")
        return try await cloudManager.absoluteCloudPath(imageURL)
    }

    @discardableResult
    func saveLogoImage(_ image: URL?) async -> URL? {
        await deleteLogoImage()

        guard let image else {
            return nil
        }

        do {
            let logoImageURL = try await getLogoImageURL()
            let logoImageFolderURL = try await getLogoImageFolderURL()
            
            let imageData = try Data(contentsOf: image)
            
            let relativeFolderPath = try await cloudManager.relativeCloudPath(logoImageFolderURL)
            try await cloudManager.createFolder(at: relativeFolderPath)
            
            let relativeFilePath = try await cloudManager.relativeCloudPath(logoImageURL)
            try await cloudManager.save(imageData, at: relativeFilePath)
            
            return try await cloudManager.absoluteCloudPath(logoImageURL)
        } catch {
            print("Error saving Profile CoDriver logo: \(error)")
            return nil
        }
    }

    @discardableResult
    func deleteLogoImage() async -> Bool {
        do {
            let logoImageFolderURL = try await getLogoImageFolderURL()
            return try await baseFileRepository.delete(logoImageFolderURL)
        } catch {
            print("Error deleting Profile CoDriver Logos folder: \(error)")
            return false
        }
    }
}
