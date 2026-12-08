// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

extension Data {
    var type: DataFileType {
        let array = [UInt8](self)
        let ext: DataFileType
        switch (array[0]) {
            case 0xFF:
                ext = .jpg
            case 0x89:
                ext = .png
            case 0x47:
                ext = .gif
            case 0x49, 0x4D :
                ext = .tiff
            default:
                ext = .unknown
        }
        return ext
    }
    
    var prettyJson: String? {
        guard let object = try? JSONSerialization.jsonObject(with: self, options: []),
              let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted]),
              let prettyPrintedString = String(data: data, encoding:.utf8) else { return nil }
        
        return prettyPrintedString
    }
}

enum DataFileType {
    case jpg
    case png
    case gif
    case tiff
    case unknown
}
