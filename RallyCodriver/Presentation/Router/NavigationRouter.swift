// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import NavigationStack
import SwiftUI

// MARK: - Navigation types
enum NavigationRouterType {
    case splash
    case main
    case pdf
    case document
    case notes
    case settings
    case appSettings
    case profile
    case templateSettings
    case trash
}

enum NavigationParameterKey: String {
    case pdfURL = "PRF_URL"
    case document = "DOCUMENT"
    case safeArea = "SAFE_AREA"
    case stageRunSelected = "STAGE_RUN_SELECTED"
    case splitsToCompare = "SPLITS_TO_COMPARE"
    case settingsTemplate = "SETTINGS_TEMPLATE"
    case goFirstPage = "GO_FIRST_PAGE"
}

typealias NavigationParameters = [NavigationParameterKey: Any]

@MainActor
final class NavigationRouter: ObservableObject {
    // MARK: - Public properties
    let navStack: NavigationStackCompat
    
    // MARK: - Initilializers
    init(navStack: NavigationStackCompat) {
        self.navStack = navStack
    }
    
    // MARK: - Public functions
    func back() {
        navStack.pop()
    }
    
    func push(to destinationType: NavigationRouterType, with parameters: NavigationParameters? = nil) {
        switch destinationType {
            case .splash: break
            case .main: pushToMain(with: parameters)
            case .pdf: pushToPDF(with: parameters)
            case .document: pushToDocument(with: parameters)
            case .notes: pushToNotes(with: parameters)
            case .settings: pushToSettings(with: parameters)
            case .appSettings: pushToAppSettings(with: parameters)
            case .profile: pushToProfile(with: parameters)
            case .templateSettings: pushToTemplateSettings(with: parameters)
            case .trash: pushToTrash(with: parameters)
        }
    }
    
    func set(to destinationType: NavigationRouterType, with parameters: NavigationParameters? = nil) {
        navStack.pop(to: .root)
        push(to: destinationType, with: parameters)
    }
    
    // MARK: - Private functions
    private func pushToMain(with parameters: NavigationParameters? = nil) {
        navStack.push(
            MainView(state: MainState())
        )
    }
    
    private func pushToPDF(with parameters: NavigationParameters? = nil) {
        guard let pdfURL = parameters?[.pdfURL] as? URL else { return }

        navStack.push(
            RCPDFView(pdfURL: pdfURL)
        )
    }
    
    private func pushToDocument(with parameters: NavigationParameters? = nil) {
        guard let document = parameters?[.document] as? DocumentData else { return }

        navStack.push(
            DocumentView(state: DocumentState(document: document))
        )
    }
    
    private func pushToNotes(with parameters: NavigationParameters? = nil) {
        guard let document = parameters?[.document] as? DocumentData,
              let safeAreaSize = parameters?[.safeArea] as? EdgeInsets,
              let goFirstPage = parameters?[.goFirstPage] as? Bool,
              let stageRunSelected = parameters?[.stageRunSelected] as? StageRunData else {
            return
        }
        
        let notesState: NotesState = .init(
            document: document,
            stageRunSelected: stageRunSelected,
            splitsToCompare: parameters?[.splitsToCompare] as? SplitsToCompare
        )
        
        let canvasState: CanvasState = .init(viewSafeAreaSize: safeAreaSize,
                                             delegate: notesState as CanvasStateDelegate)
        
        if (goFirstPage) {
            canvasState.goFirstPage = true
        }
        
        notesState.delegate = canvasState as NotesStateDelegate

        let view = NotesView(
            state: notesState,
            canvasState: canvasState
        )
        
        navStack.push(view)
    }
    
    private func pushToSettings(with parameters: NavigationParameters? = nil) {
        if let documentData = parameters?[.document] as? DocumentData {
            navStack.push(
                SettingsView(
                    state: .init(
                        settingsType: .fromNotes,
                        document: documentData
                    )
                )
            )
        } else if let settingsTemplate = parameters?[.settingsTemplate] as? SettingsData {
            navStack.push(
                SettingsView(
                    state: .init(settingsType: .fromGlobal,
                                 settingsTemplate: settingsTemplate)
                )
            )
        }
    }
    
    private func pushToAppSettings(with parameters: NavigationParameters? = nil) {
        navStack.push(
            CodriverContactView(
                state: .init()
            )
        )
    }
    
    private func pushToProfile(with parameters: NavigationParameters? = nil) {
        navStack.push(
            CodriverProfileView(
                state: .init()
            )
        )
    }
    
    private func pushToTemplateSettings(with parameters: NavigationParameters? = nil) {
        navStack.push(
            SettingsTemplateView(
                state: .init()
            )
        )
    }
    
    private func pushToTrash(with parameters: NavigationParameters? = nil) {
        navStack.push(
            SettingsTrashView(
                state: .init()
            )
        )
    }
}
