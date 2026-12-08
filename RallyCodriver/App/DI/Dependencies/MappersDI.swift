// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

// MARK: - MAPPERS
func injectMappers(into container: ContainerType) {
    container.register { _ -> DateFormatterProtocol in
        DateFormatter()
    }

    container.register { _ -> JSONEncoderProtocol in
        JSONEncoder()
    }

    container.register { _ -> JSONDecoderProtocol in
        JSONDecoder()
    }
}
