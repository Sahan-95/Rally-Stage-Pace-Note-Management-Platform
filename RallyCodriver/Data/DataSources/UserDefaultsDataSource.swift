// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol UserDefaultsDataSourceProtocol {
    func string(forKey defaultName: String) -> String?
    //func integer(forKey defaultName: String) -> Int
    //func float(forKey defaultName: String) -> Float
    func double(forKey defaultName: String) -> Double
    func bool(forKey defaultName: String) -> Bool
    func data(forKey defaultName: String) -> Data?
    func set(_ value: Any?, forKey defaultName: String)
    func removeObject(forKey defaultName: String)
    func synchronize() -> Bool
}

extension NSUbiquitousKeyValueStore: UserDefaultsDataSourceProtocol { }
