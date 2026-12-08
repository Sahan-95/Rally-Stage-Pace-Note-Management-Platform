// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum DataValidationType: String, Codable {
    case email
    case code
    case lowercase
    case uppercase
    case numbers
    case length
}

enum DataValidationState: String, Codable {
    case pending
    case validated
    case invalid
}

struct DataValidation: Codable, Hashable {
    let id: Int
    let type: DataValidationType
    let description: String
    let validation: String
    var state: DataValidationState
    var message: String {
        description.localized
    }

    func copy(
        id: Int? = nil,
        type: DataValidationType? = nil,
        description: String? = nil,
        validation: String? = nil,
        state: DataValidationState? = nil
    ) -> Self {
        DataValidation.init(
            id: id ?? self.id,
            type:  type ?? self.type,
            description: description ?? self.description,
            validation: validation ?? self.validation,
            state: state ?? self.state
        )
    }
}
