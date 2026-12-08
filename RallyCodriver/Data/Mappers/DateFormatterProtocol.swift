// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol DateFormatterProtocol {
    func setFormat(_ format: String)
    func string(from date: Date) -> String
    func date(from string: String) -> Date?
}

extension DateFormatter: DateFormatterProtocol {
    static let defaultDateFormat = "dd/MM/yyyy"

    func setFormat(_ format: String) {
        dateFormat = format
    }
}
