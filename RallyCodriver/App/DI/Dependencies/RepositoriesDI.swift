// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

// MARK: - REPOSITORIES
func injectRepositories(into container: ContainerType) {
    container.register { _ -> DataValidationsRepositoryProtocol in
        DataValidationsRepository()
    }
    
    container.register { _ -> DocumentRepositoryProtocol in
        DocumentRepository()
    }

    container.register { _ -> PDFRepositoryProtocol in
        PDFRepository()
    }

    container.register { _ -> SettingsRepositoryProtocol in
        SettingsRepository()
    }
    
    container.register { _ -> BaseFileRepositoryProtocol in
        BaseFileRepository()
    }

    container.register { _ -> ArchivesRepositoryProtocol in
        ArchivesRepository()
    }
    
    container.register { _ -> TrashRepositoryProtocol in
        TrashRepository()
    }
}
