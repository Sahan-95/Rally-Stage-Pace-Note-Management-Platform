// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

// MARK: - USE CASES
func injectUseCases(into container: ContainerType) {
    container.register { _ -> GetFirstRunUseCaseProtocol in
        GetFirstRunUseCase()
    }
    
    container.register { _ -> GetHeaderToolbarItemsUseCaseProtocol in
        GetHeaderToolbarItemsUseCase()
    }

    container.register { _ -> SaveNoteDataUseCaseProtocol in
        SaveNoteDataUseCase()
    }

    container.register { _ -> DeleteDocumentUseCaseProtocol in
        DeleteDocumentUseCase()
    }
    
    container.register { _ -> ExportNoteUseCaseProtocol in
        ExportNoteUseCase()
    }
    
    container.register { _ -> SaveDocumentUseCaseProtocol in
        SaveDocumentUseCase()
    }

    container.register { _ -> GetDocumentDataUseCaseProtocol in
        GetDocumentDataUseCase()
    }

    container.register { _ -> GetRootFoldersUseCaseProtocol in
        GetRootFoldersUseCase()
    }

    container.register { _ -> CreateFolderUseCaseProtocol in
        CreateFolderUseCase()
    }
    
    container.register { _ -> DeleteArchiveUseCaseProtocol in
        DeleteArchiveUseCase()
    }
    
    container.register { _ -> SaveSettingsUseCaseProtocol in
        SaveSettingsUseCase()
    }
    
    container.register { _ -> GetSettingsUseCaseProtocol in
        GetSettingsUseCase()
    }
    
    container.register { _ -> DeleteSettingsUseCaseProtocol in
        DeleteSettingsUseCase()
    }

    container.register { _ -> SearchFilesUseCaseProtocol in
        SearchFilesUseCase()
    }

    container.register { _ -> GetArchiveNavigationStackUseCaseProtocol in
        GetArchiveNavigationStackUseCase()
    }

    container.register { _ -> CopyArchiveUseCaseProtocol in
        CopyArchiveUseCase()
    }

    container.register { _ -> MoveArchiveUseCaseProtocol in
        MoveArchiveUseCase()
    }

    container.register { _ -> RenameArchiveUseCaseProtocol in
        RenameArchiveUseCase()
    }

    container.register { _ -> ImportFilesUseCaseProtocol in
        ImportFilesUseCase()
    }

    container.register { _ -> GetCanvasToolsUseCaseProtocol in
        GetCanvasToolsUseCase()
    }

    container.register { _ -> GetNotebookSettingsUseCaseProtocol in
        GetNotebookSettingsUseCase()
    }

    container.register { _ -> LoadRallyOnActionUseCaseProtocol in
        LoadRallyOnActionUseCase()
    }

    container.register { _ -> SaveRallyOnActionUseCaseProtocol in
        SaveRallyOnActionUseCase()
    }
    
    container.register { _ -> SaveCodriverProfileUseCaseProtocol in
        SaveCodriverProfileUseCase()
    }

    container.register { _ -> GetStageInfoDefaultsUseCaseProtocol in
        GetStageInfoDefaultsUseCase()
    }
    
    container.register { _ -> ActiveFileUseCaseProtocol in
        ActiveFileUseCase()
    }
    
    container.register { _ -> GetTrashArchivesUseCaseProtocol in
        GetTrashArchivesUseCase()
    }
    
    container.register { _ -> DeleteArchiveUseCaseProtocol in
        DeleteArchiveUseCase()
    }
    
    container.register { _ -> CreateSettingsTrashUseCaseProtocol in
        CreateSettingsTrashUseCase()
    }
    
    container.register { _ -> SendToTrashUseCaseProtocol in
        SendToTrashUseCase()
    }
    
    container.register { _ -> DeleteTrashUseCaseProtocol in
        DeleteTrashUseCase()
    }

    container.register { _ -> RestoreTrashArchivesUseCaseProtocol in
        RestoreTrashArchivesUseCase()
    }

    container.register { _ -> UpdateRallyOnActionUseCaseProtocol in
        UpdateRallyOnActionUseCase()
    }
}
