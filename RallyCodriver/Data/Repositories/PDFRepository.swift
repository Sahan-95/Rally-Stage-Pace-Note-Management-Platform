// Copyright ©2023 Rally Solutions. All rights reserved.

import UIKit
import AVFoundation
import PDFKit

class PDFRepository: BaseFileRepository, PDFRepositoryProtocol {
    private let fileManager = FileManager.default
    private let fileExtension = ".\(FileType.pdf.rawValue)"
    @MainActor private var cloudManager = CloudManager.shared
        
    func saveExportedPdfBlock(images: [UIImage], to tempPdfUrl: URL, append: Bool) async {
        do {
            let renderer = UIGraphicsPDFRenderer(bounds: Constants.pdfImageRect)
            let data = renderer.pdfData { context in
                for image in images {
                    context.beginPage(withBounds: Constants.pdfImageRect, pageInfo: [:])
                    let imageRect = AVMakeRect(aspectRatio: image.size, insideRect: Constants.pdfImageRect)
                    image.draw(in: imageRect)
                }
            }

            if append, FileManager.default.fileExists(atPath: tempPdfUrl.path) {
                // Si estamos en modo append, concatenamos al PDF temporal existente
                try appendPDFData(data, to: tempPdfUrl)
            } else {
                // Si no, creamos el PDF temporal desde cero
                try data.write(to: tempPdfUrl)
            }
        } catch {
            print("Error guardando el bloque del PDF: \(error)")
        }
    }

    func uploadPdfToCloud(pdfUrl: URL, exportFolder: URL, fileName: String) async -> URL? {
        let pdfFolderUrl: URL
        if isDirectory(exportFolder) {
            pdfFolderUrl = exportFolder
        } else {
            pdfFolderUrl = exportFolder.deletingLastPathComponent()
        }

        let formattedPdfFile = fileName.trimmingCharacters(in: .whitespacesAndNewlines).appending(fileExtension)
        let pdfFile = pdfFolderUrl.appending(path: formattedPdfFile)

        do {
            let data = try Data(contentsOf: pdfUrl)

            let relativePath = try await cloudManager.relativeCloudPath(pdfFile)
            try await cloudManager.save(data, at: relativePath)

            return pdfFile
        } catch {
            print("Error subiendo el PDF al cloud: \(error)")
            return nil
        }
    }

    private func appendPDFData(_ newPDFData: Data, to pdfUrl: URL) throws {
        // Abre el PDF existente en la URL
        guard let existingPdfDocument = PDFDocument(url: pdfUrl) else {
            throw NSError(domain: "Error abriendo el PDF existente", code: 1, userInfo: nil)
        }

        // Crea un documento PDF temporal con los nuevos datos
        guard let newPdfDocument = PDFDocument(data: newPDFData) else {
            throw NSError(domain: "Error creando PDF a partir de los nuevos datos", code: 2, userInfo: nil)
        }

        // Añade las nuevas páginas al documento PDF existente
        let pageCount = newPdfDocument.pageCount
        for pageIndex in 0..<pageCount {
            if let page = newPdfDocument.page(at: pageIndex) {
                existingPdfDocument.insert(page, at: existingPdfDocument.pageCount)
            }
        }

        // Guarda el PDF actualizado en la misma URL
        if !existingPdfDocument.write(to: pdfUrl) {
            throw NSError(domain: "Error guardando el PDF actualizado", code: 3, userInfo: nil)
        }
    }
}
