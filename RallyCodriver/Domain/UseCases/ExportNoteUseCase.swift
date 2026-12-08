// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import UIKit

protocol ExportNoteUseCaseProtocol {
    func savePdfBlock(mountedImages: [UIImage], to tempPdfUrl: URL, append: Bool) async
    func uploadPdfToCloud(pdfUrl: URL, exportFolder: URL, fileName: String) async -> URL?
}

final class ExportNoteUseCase: ExportNoteUseCaseProtocol {
    @Injected private var pdfRepository: PDFRepositoryProtocol

    func savePdfBlock(mountedImages: [UIImage], to tempPdfUrl: URL, append: Bool) async {
        await pdfRepository.saveExportedPdfBlock(images: mountedImages, to: tempPdfUrl, append: append)
    }
    
    func uploadPdfToCloud(pdfUrl: URL, exportFolder: URL, fileName: String) async -> URL? {
        await pdfRepository.uploadPdfToCloud(pdfUrl: pdfUrl, exportFolder: exportFolder, fileName: fileName)
    }
}
