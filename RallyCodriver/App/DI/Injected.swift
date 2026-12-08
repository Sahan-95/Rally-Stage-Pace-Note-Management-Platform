// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

@propertyWrapper
class Injected<T> {
    private var container: ContainerType {
        __InjectedContainerProvider.container
    }

    private lazy var _wrappedValue: T = {
        do {
            return try container.resolve()
        } catch {
            fatalError(error.localizedDescription)
        }
    }()

    var wrappedValue: T {
        _wrappedValue
    }

    init() {}
}

// swiftlint:disable all
struct __InjectedContainerProvider {
    static var container: ContainerType!
}

