// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

enum ContainerRetainPolicy {
    case `default` // creates a new instance each time
    case strong // holds the instance during the lifetime of the container
}

enum ContainerError: Error {
    case missingFactoryMethod(Any)
}

protocol ContainerType {
    func register<T>(with policy: ContainerRetainPolicy, builder: @escaping (ContainerType) throws -> T)
    func resolve<T>() throws -> T!
}

extension ContainerType {
    func register<T>(builder: @escaping (ContainerType) throws -> T) {
        register(with: .default, builder: builder)
    }
}

class Container: ContainerType {
    private struct Factory {
        let policy: ContainerRetainPolicy
        let build: (ContainerType) throws -> Any
    }

    private var factories: [String: Factory] = [:]

    private var instances: [String: Any] = [:]

    init() {}

    func register<T>(with policy: ContainerRetainPolicy, builder: @escaping (ContainerType) throws -> T) {
        let key = String(reflecting: T.self)

        instances[key] = nil

        factories[key] = Factory(policy: policy, build: builder)
    }

    func resolve<T>() throws -> T! {
        let key = String(reflecting: T.self)
        guard let factory = factories[key] else {
            throw ContainerError.missingFactoryMethod(T.self)
        }

        switch factory.policy {
            case .default:
                return try factory.build(self) as? T
            case .strong:
                if let instance = instances[key] as? T {
                    return instance
                }

                let instance = try factory.build(self) as? T
                instances[key] = instance

                return instance
        }
    }
}
