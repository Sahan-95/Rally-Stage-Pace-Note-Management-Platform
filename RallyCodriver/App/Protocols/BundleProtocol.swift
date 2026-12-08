// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol BundleProtocol {
    var infoDictionary: [String: Any]? { get }
    var bundleIdentifier: String? { get }
    var servicesURL: [String: Any]? { get }
    var serviceBaseURL: String? { get }

    func url(forResource name: String?, withExtension ext: String?) -> URL?
    func path(forResource name: String?, ofType ext: String?) -> String?
    
}

extension BundleProtocol {
    private var appVersionKey: String {
        "CFBundleShortVersionString"
    }

    private var bundleVersionKey: String {
        "CFBundleVersion"

    }

    private var displayNameKey: String {
        "CFBundleDisplayName"
    }


    var currentAppVersion: String? {
        infoDictionary?[appVersionKey] as? String
    }

    var currentBundleVersion: String? {
        infoDictionary?[bundleVersionKey] as? String
    }

    var displayName: String? {
        infoDictionary?[displayNameKey] as? String
    }


    var servicesURL: [String: Any]? {
        infoDictionary?["urls"] as? [String: Any]
    }

    var serviceBaseURL: String? {
        guard let apiProtocol = infoDictionary?["server_protocol"] as? String,
              let apiUrl = infoDictionary?["server_url"] as? String
        else {
            return nil
        }

        return "\(apiProtocol)://\(apiUrl)"
    }
}

extension Bundle: BundleProtocol {}
