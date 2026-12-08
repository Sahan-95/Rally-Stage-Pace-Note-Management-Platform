// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import UIKit

protocol PDFRepositoryProtocol {
    func saveExportedPdfBlock(images: [UIImage], to tempPdfUrl: URL, append: Bool) async
    func uploadPdfToCloud(pdfUrl: URL, exportFolder: URL, fileName: String) async -> URL?
}
