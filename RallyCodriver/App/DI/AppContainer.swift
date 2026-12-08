// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

final class AppContainer {
    // MARK: - Singleton
    public static let shared = AppContainer()
    private init() {
        self.container = Container()
        __InjectedContainerProvider.container = self.container
    }
    
    // MARK: - Properties
    private let container: ContainerType
        
    // MARK: - Initialize
    /// Initialize framework configuration
    public func configure() {
        injectDependencies(into: container)
    }
}
