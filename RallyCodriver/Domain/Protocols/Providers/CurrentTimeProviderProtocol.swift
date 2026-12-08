// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import Combine

protocol CurrentTimeProviderProtocol {
    var currentTimePublisher: AnyPublisher<TimeInterval, Never> { get }

    func start()
    func stop()
}
