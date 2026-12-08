// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol JSONEncoderProtocol {
    func encode<T: Encodable>(_ value: T) throws -> Data
}

extension JSONEncoder: JSONEncoderProtocol {}
