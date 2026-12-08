//
//  DocumentPicker.swift
//  RallyCodriver
//
//  Created by Pablo Oramas on 9/10/24.
//

import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct DocumentPickerView: UIViewControllerRepresentable {
    typealias UIViewControllerType = UIDocumentPickerViewController

    var openingFolderUrl: URL? = nil
    var allowedContentTypes: [UTType] = [ .pdf ]
    var allowsMultipleSelection: Bool = false
    var onSelected: (([URL]) -> Void)? = nil

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let viewController = UIDocumentPickerViewController(forOpeningContentTypes: allowedContentTypes)
        viewController.allowsMultipleSelection = allowsMultipleSelection
        viewController.directoryURL = openingFolderUrl
        viewController.delegate = context.coordinator
        return viewController
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {
        // No need to update the view controller
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onSelected: onSelected)
    }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        private var onSelected: (([URL]) -> Void)? = nil

        init(onSelected: (([URL]) -> Void)?) {
            self.onSelected = onSelected
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentAt url: URL) {
            onSelected?([url])
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            onSelected?(urls)
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) { }
    }
}
