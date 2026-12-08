// Copyright ©2023 Rally Solutions. All rights reserved.

import PencilKit

extension PKInkingTool.InkType: Codable {
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
            case .pen: try container.encode("pen")
            case .pencil: try container.encode("pencil")
            case .marker: try container.encode("marker")
            @unknown default:
                throw EncodingError.invalidValue(
                    self,
                    EncodingError.Context(
                        codingPath: encoder.codingPath,
                        debugDescription: "Invalid InkType value"
                    )
                )
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)

        switch rawValue {
            case "pen": self = .pen
            case "pencil": self = .pencil
            case "marker": self = .marker
            default: throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid InkType value"
            )
        }
    }
}
