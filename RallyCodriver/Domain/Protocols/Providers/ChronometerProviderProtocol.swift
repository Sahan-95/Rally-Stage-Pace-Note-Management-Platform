// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import Combine

protocol ChronometerProviderProtocol {
    var timePublisher: AnyPublisher<ChronometerData, Never> { get }
    
    func start()
    func stop()
    func reset()
}
