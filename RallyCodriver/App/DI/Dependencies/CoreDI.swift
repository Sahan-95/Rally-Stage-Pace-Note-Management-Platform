// Copyright ©2023 Rally Solutions. All rights reserved.

import UIKit

// MARK: - CORE
func injectCore(into container: ContainerType) {
    container.register { _ -> ApplicationProtocol in
        UIApplication.shared
    }
    
    container.register { _ -> BundleProtocol in
        Bundle.main
    }
}
