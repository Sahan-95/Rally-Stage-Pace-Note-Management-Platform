// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import Combine

final class CurrentTimeProvider: CurrentTimeProviderProtocol {
    var currentTimePublisher: AnyPublisher<TimeInterval, Never> {
        timeSubject.eraseToAnyPublisher()
    }

    private var cancellables = Set<AnyCancellable>()
    private let timeSubject = CurrentValueSubject<TimeInterval, Never>(0)


    func start() {
        Timer.publish(every: 1.0, on: .main, in: .default)
            .autoconnect()
            .receive(on: DispatchQueue.global(qos: .background))
            .sink { [weak self] _ in
                self?.updateTime()
            }
            .store(in: &cancellables)
    }

    func stop() {
        cancellables.forEach { $0.cancel() }
        cancellables.removeAll()
    }

    private func updateTime() {
        timeSubject.send(Date().timeIntervalSince1970)
    }
}
