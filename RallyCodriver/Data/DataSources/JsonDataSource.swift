// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol JsonDataSourceProtocol: AnyObject {
    func load<T: Decodable>(_ filename: String) -> T
}

final class JsonDataSource: JsonDataSourceProtocol {
    @Injected private var bundle: BundleProtocol
    @Injected private var jsonDecoder: JSONDecoderProtocol

    private enum Keys {
        static let jsonType = "json"
    }

    init() {}
    
    func load<T: Decodable>(_ filename: String) -> T {
        let data: Data
        
        guard let filePath = bundle.path(forResource: filename, ofType: Keys.jsonType) else {
            fatalError("Couldn't find file \(filename) in main bundle")
        }
        
        do {
            let fileUrl = URL(fileURLWithPath: filePath)
            data = try Data(contentsOf: fileUrl)
        } catch {
            fatalError("Couldn't load file \(filename) from main bundle:\n\(error)")
        }
        
        do {
            return try jsonDecoder.decode(T.self, from: data)
        } catch {
            fatalError("Couldn't parse file \(filename) as \(T.self):\n\(error)")
        }
    }
}
