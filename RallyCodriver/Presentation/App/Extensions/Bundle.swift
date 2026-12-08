// Copyright ©2023 Rally Solutions. All rights reserved.

import UIKit

extension Bundle {
    var releaseVersionNumber: String? {
        return infoDictionary?["CFBundleShortVersionString"] as? String
    }
    
    var buildVersionNumber: String? {
        return infoDictionary?["CFBundleVersion"] as? String
    }
    
    var releaseAndBuildVersion: String? {
        return String(format: .releaseBuildVersion,
                      releaseVersionNumber ?? "",
                      buildVersionNumber ?? "")
    }
}
