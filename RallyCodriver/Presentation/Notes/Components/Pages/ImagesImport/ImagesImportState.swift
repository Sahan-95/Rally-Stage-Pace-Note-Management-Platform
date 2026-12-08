// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import PencilKit
import PDFKit

@MainActor
final class ImagesImportState: ObservableObject {
    // MARK: - Private properties
    @Injected var getDocumentDataUseCase: GetDocumentDataUseCaseProtocol
    
    // MARK: - Public properties
    @Published var canvases: [CanvasViewData] = .init()
    @Published var selectedCanvases: [Int] = .init()
    @Published var showMessageBanner: Bool = false
    @Published var messageBannerData: MessageBannerView.BannerData?
    @Published var showSelectImages: Bool = false
    @Published var showLoadingSelect: Bool = false
    @Published var showLoadingImport: Bool = false
    @Published var showDocumentPicker: Bool = false
    
    var toImport: [CanvasViewData] {
        selectedCanvases.sorted().compactMap { canvases[$0] }
    }
        
    // MARK: - Public functions
    func addImages(images: [Data]) {
        print("Iniciando la adición de imágenes. Total de imágenes: \(images.count)")
        
        Task { [weak self] in
            self?.canvases.removeAll()
            for (index, item) in images.enumerated() {
                print("Creando canvas para la imagen en la posición \(index + 1)")
                self?.createPageWithImage(
                    image: item,
                    position: index
                )
            }
            self?.selectedCanvases.removeAll()
            if self?.canvases.count ?? 0 > 0 {
                self?.selectedCanvases = Array(0...((self?.canvases.count ?? 1) - 1))
            }
            self?.showLoadingSelect = false
            print("Imágenes añadidas con éxito.")
        }
    }
    
    func onDocumentSelected(_ urls: [URL]) {
        guard let firstUrl = urls.first else { return }
        onImportConfirm(file: firstUrl)
    }

    func onImportConfirm(file: URL) {
        defer { showDocumentPicker = false }

        Task { [weak self] in
            guard let self = self else { return }
            
            self.showLoadingSelect = true
            await self.handlePDFImport(url: file)
            self.showLoadingSelect = false
        }
    }
    
    // MARK: - Public functions
    func handlePDFImport(url: URL) async {
        let _ = url.startAccessingSecurityScopedResource()
        defer { url.stopAccessingSecurityScopedResource() }
        
        if !isFileDownloadedLocally(url: url) {
            await downloadFileFromCloud(url: url)
        }
        
        try? await Task.sleep(nanoseconds: Constants.downloadCloudFileRetryDelay)
        await attemptToCopyFile(url: url, retryCount: Constants.downloadCloudFileRetryCount)
    }

    // MARK: - Private functions
    private func createPageWithImage(image: Data, position: Int) {
        canvases.insert(
            .init(
                id: .init(),
                canvasRendition: .init(),
                canvasImage: image,
                splitActions: .init(
                    removeSplit: { id in

                    },
                    addSplit: { pageId, touchPoint in

                    },
                    moveSplit: { split, pageId, touchPoint in

                    },
                    isAddSplitTapped: { false }
                )
            ),
            at: position
        )
    }
    
    private func extractImagesFromPDF(url: URL, batchSize: Int = 5) async -> [Data]? {
        guard let pdfDocument = PDFDocument(url: url) else {
            print("Error: No se pudo cargar el documento PDF desde la URL.")
            return nil
        }

        var images = [Data]()
        let totalPageCount = pdfDocument.pageCount

        for batchStart in stride(from: 0, to: totalPageCount, by: batchSize) {
            let batchEnd = min(batchStart + batchSize, totalPageCount)

            for pageIndex in batchStart..<batchEnd {
                guard let page = pdfDocument.page(at: pageIndex) else {
                    print("Advertencia: No se pudo cargar la página en el índice \(pageIndex)")
                    continue
                }

                let pageRect = page.bounds(for: .mediaBox)
                let renderer = UIGraphicsImageRenderer(size: pageRect.size)
                let image = renderer.image { context in
                    UIColor.white.set()
                    context.fill(pageRect)
                    context.cgContext.translateBy(x: 0.0, y: pageRect.size.height)
                    context.cgContext.scaleBy(x: 1.0, y: -1.0)
                    page.draw(with: .mediaBox, to: context.cgContext)
                }

                if let imageData = image.pngData() {
                    images.append(imageData)
                }
            }
            await Task.yield()
        }
        return images
    }
        
    private func copyFileToTemporaryLocation(url: URL) -> URL? {
        let fileManager = FileManager.default
        let tempDir = FileManager.default.temporaryDirectory
        let tempFileURL = tempDir.appendingPathComponent(url.lastPathComponent)

        do {
            if fileManager.fileExists(atPath: tempFileURL.path) {
                try fileManager.removeItem(at: tempFileURL)
            }
            try fileManager.copyItem(at: url, to: tempFileURL)
            print("Archivo copiado a ubicación temporal: \(tempFileURL.path)")
            return tempFileURL
        } catch {
            print("Error al copiar el archivo a la ubicación temporal: \(error)")
            return nil
        }
    }
    
    private func isFileDownloadedLocally(url: URL) -> Bool {
        do {
            let resourceValues = try url.resourceValues(forKeys: [
                .isUbiquitousItemKey,
                .ubiquitousItemDownloadingStatusKey
            ])
            
            if resourceValues.isUbiquitousItem ?? false {
                if let downloadingStatus = resourceValues.ubiquitousItemDownloadingStatus {
                    return downloadingStatus == URLUbiquitousItemDownloadingStatus.downloaded
                }
            }
        } catch {
            print("Error al verificar si el archivo está descargado: \(error)")
        }
        return true
    }

    private func downloadFileFromCloud(url: URL) async {
        do {
            // Pausa breve para dar inicio a la descarga
            try await Task.sleep(nanoseconds: Constants.downloadCloudFileDelay)
            
            // Inicia la descarga del archivo si está en la nube
            try FileManager.default.startDownloadingUbiquitousItem(at: url)
            print("Archivo en la nube, comenzando descarga...")
            
            var fileDownloaded = false
            let timeout: TimeInterval = Constants.downloadCloudFileTimeout
            let startTime = Date()
            
            while !fileDownloaded && Date().timeIntervalSince(startTime) < timeout {
                // Revisamos el estado de descarga y si el archivo ya está disponible
                let resourceValues = try url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey])
                
                if let downloadingStatus = resourceValues.ubiquitousItemDownloadingStatus {
                    // Verificar si el estado es 'descargado'
                    if downloadingStatus == .downloaded {
                        fileDownloaded = true
                        print("Descarga completada exitosamente (estado 'downloaded').")
                        break
                    }
                }
                
                // Comprobamos directamente si el archivo ya existe en el sistema de archivos
                if FileManager.default.fileExists(atPath: url.path) {
                    fileDownloaded = true
                    print("Descarga completada exitosamente (archivo detectado en la ruta).")
                    break
                }
                
                // Si no se ha descargado, esperamos un poco más
                try await Task.sleep(nanoseconds: 500_000_000) // 0.5 segundos entre chequeos
            }
            
            if !fileDownloaded {
                print("Error: Tiempo de espera agotado. El archivo no se descargó a tiempo.")
            }
        } catch {
            print("Error al descargar archivo desde la nube: \(error)")
        }
    }

    private func attemptToCopyFile(url: URL, retryCount: Int) async {
        for attempt in 1...retryCount {
            // Normalizamos el nombre del archivo para evitar problemas con los caracteres acentuados
            let normalizedFileName = url.lastPathComponent.precomposedStringWithCanonicalMapping
            let normalizedURL = url.deletingLastPathComponent().appendingPathComponent(normalizedFileName)
            
            print("Intentando copiar el archivo con nombre normalizado: \(normalizedFileName)")

            // Verificamos si el archivo realmente existe antes de intentar copiarlo
            if FileManager.default.fileExists(atPath: normalizedURL.path) {
                print("El archivo existe en la ubicación: \(normalizedURL.path), intento \(attempt).")
            } else {
                print("El archivo no se encuentra en la ubicación: \(normalizedURL.path), intento \(attempt).")
                if attempt < retryCount {
                    print("Reintentando descarga del archivo...")
                    await downloadFileFromCloud(url: normalizedURL)
                    try? await Task.sleep(nanoseconds: Constants.downloadCloudFileRetryDelay)
                    continue
                } else {
                    print("Error: No se pudo encontrar el archivo tras \(retryCount) intentos.")
                    return
                }
            }

            // Intentamos copiar el archivo a la ubicación temporal usando la URL normalizada
            if let tempURL = copyFileToTemporaryLocation(url: normalizedURL) {
                if let pdfImages = await extractImagesFromPDF(url: tempURL, batchSize: Constants.importPDFBlockSize) {
                    addImages(images: pdfImages)
                    return
                } else {
                    print("Error al extraer imágenes del PDF en el intento \(attempt).")
                }
            } else {
                print("Error al copiar el archivo a la ubicación temporal en el intento \(attempt).")
            }

            // Reintentamos si es necesario
            if attempt < retryCount {
                print("Reintentando copia del archivo...")
                try? await Task.sleep(nanoseconds: Constants.downloadCloudFileRetryDelay)
            }
        }

        print("Error: No se pudo copiar el archivo a la ubicación temporal tras \(retryCount) intentos.")
    }
}
