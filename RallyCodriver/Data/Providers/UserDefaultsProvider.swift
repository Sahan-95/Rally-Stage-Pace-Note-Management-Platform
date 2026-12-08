// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

// MARK: - Class DefaultsDataSource
final class UserDefaultsProvider: UserDefaultsProviderProtocol {
    @Injected private var userDefaultsDataSource: UserDefaultsDataSourceProtocol
    @Injected private var jsonEncoder: JSONEncoderProtocol
    @Injected private var jsonDecoder: JSONDecoderProtocol

    func string(for key: UserDefaultsKey) -> String {
        userDefaultsDataSource.string(forKey: key.rawValue) ?? ""
    }

    /*
    func integer(for key: UserDefaultsKey) -> Int {
        userDefaultsDataSource.integer(forKey: key.rawValue)
    }

    func float(for key: UserDefaultsKey) -> Float {
        userDefaultsDataSource.float(forKey: key.rawValue)
    }
*/
    func double(for key: UserDefaultsKey) -> Double {
        userDefaultsDataSource.double(forKey: key.rawValue)
    }

    func bool(for key: UserDefaultsKey) -> Bool {
        userDefaultsDataSource.bool(forKey: key.rawValue)
    }

    func get<T: Decodable>(for key: UserDefaultsKey) -> T? {
        if let loadedData = userDefaultsDataSource.data(forKey: key.rawValue) {
           return try? jsonDecoder.decode(T.self, from: loadedData)
        } else {
            return nil
        }
    }

    func set<T: Encodable>(_ value: T, for key: UserDefaultsKey) {
        if let encodedData = try? jsonEncoder.encode(value) {
            userDefaultsDataSource.set(encodedData, forKey: key.rawValue)
            _ = userDefaultsDataSource.synchronize()
        }
    }
    
    func removeValue(for key: UserDefaultsKey) {
        userDefaultsDataSource.removeObject(forKey: key.rawValue)
        _ = userDefaultsDataSource.synchronize()
    }

    func removeAll() {
        UserDefaultsKey.allCases.forEach { userDefaultsDataSource.removeObject(forKey: $0.rawValue) }
        _ = userDefaultsDataSource.synchronize()
    }
}
