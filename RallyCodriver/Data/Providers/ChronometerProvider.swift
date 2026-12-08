// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import Combine

typealias ChronometerData = (ChronometerState, TimeInterval?)

final class ChronometerProvider: ChronometerProviderProtocol {
    var timePublisher: AnyPublisher<ChronometerData, Never> {
        timeSubject.eraseToAnyPublisher()
    }

    private var startTime: Date?
    private var cancellables = Set<AnyCancellable>()
    private let timeSubject = CurrentValueSubject<ChronometerData, Never>((.initial, nil))

    func start() {
        startTime = Date()

        Timer.publish(every: 0.1, on: .main, in: .default)
            .autoconnect()
            .receive(on: DispatchQueue.global(qos: .background))
            .sink { [weak self] _ in
                guard let startTime = self?.startTime else { return }

                let elapsedTime = Date().timeIntervalSince(startTime)
                self?.timeSubject.send((.started, elapsedTime))
            }
            .store(in: &cancellables)
    }

    func stop() {
        cancellables.removeAll()
        guard let startTime else { return }

        let elapsedTime = Date().timeIntervalSince(startTime)
        timeSubject.send((.stopped, elapsedTime))
    }

    func reset() {
        cancellables.removeAll()
        startTime = nil
        timeSubject.send((.initial, nil))
    }
}
