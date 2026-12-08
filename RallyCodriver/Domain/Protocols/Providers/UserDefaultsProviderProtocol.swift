// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol UserDefaultsProviderProtocol {
    func string(for key: UserDefaultsKey) -> String
    //func integer(for key: UserDefaultsKey) -> Int
    //func float(for key: UserDefaultsKey) -> Float
    func double(for key: UserDefaultsKey) -> Double
    func bool(for key: UserDefaultsKey) -> Bool
    func get<T: Decodable>(for key: UserDefaultsKey) -> T?
    func set<T: Encodable>(_ value: T, for key: UserDefaultsKey)
    func removeAll()
    func removeValue(for key: UserDefaultsKey)

}

enum UserDefaultsKey: String, CaseIterable {
    case cancelTutorial = "cancelTutorialFlag"
    case launchedBefore = "hasBeenLaunchedBeforeFlag"
    case updatedToLastVersion = "updatedToVersion15DoneFlag"
    case activeArchives = "activeArchives"
    case rallyOnAction = "rallyOnActionSelected"
    case codriverProfile = "codriverProfile"
    case codriverProfileLogo = "codriverProfileLogo"
    case favoriteSetting = "favoriteSetting"
    case codriverLanguage = "codriverLanguage"
    case trashArchives = "trashArchives"
}
