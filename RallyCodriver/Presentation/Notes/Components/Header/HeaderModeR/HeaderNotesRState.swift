// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI
import Combine
import AudioToolbox

@MainActor
class HeaderNotesRState: ObservableObject {
    // MARK: Injected properties
    @Injected private var currentTimeProvider: CurrentTimeProviderProtocol
    @Injected private var chronometerProvider: ChronometerProviderProtocol

    // MARK: Published properties
    @Published var currentTime: String = Constants.emptyStartTimeSeconds
    @Published var chronometerState: ChronometerState = .initial
    @Published var chronometerMode: ChronometerMode = .automatic
    @Published var chronometerTimed: String = Constants.emptyChronometer
    @Published var stageStartTime: String?
    @Published var partialDistanceMoved: String = Constants.zeroDistance
    @Published var totalDistanceMoved: String = Constants.zeroDistance

    // MARK: Public properties
    weak var delegate: HeaderNotesDelegate? = nil
    var chronometerTimedInterval: TimeInterval = 0

    // MARK: Private properties
    private var cancellablesTimers = Set<AnyCancellable>()
    private var stageDistance: Double


    // MARK: - Initializers
    init(stageDistance: Double,
         stageStartTime: String? = nil) {
        self.stageDistance = stageDistance
        self.stageStartTime = stageStartTime
        self.totalDistanceMoved = stageDistance.formattedGPSDistanceWithoutUnits
    }

    // MARK: - Public functions -
    func onHeaderAppear() {
        setTimersObservers()
        currentTimeProvider.start()
    }

    func onChangeModePressed() {
        cancellablesTimers.forEach { $0.cancel() }
        cancellablesTimers.removeAll()

        if chronometerState != .initial {
            chronometerState = .initial
            chronometerProvider.reset()
        }

        chronometerProvider.stop()
        currentTimeProvider.stop()
    }

    func updateToolbarItemPressed(_ toolbarItem: any ToolbarItem) {
        guard let item = toolbarItem as? ToolbarAction,
              item.type == .gps else { return }

        updateTotalTripMessage(0)
        updatePartialTripMessage(0)
    }

    func onChronometerPressed() {
        chronometerState = chronometerState.nextState
        switch chronometerState {
            case .initial:
                chronometerProvider.reset()

            case .started:
                chronometerProvider.start()
                delegate?.onChronometerStateChanged(.started, nil)

            case .stopped:
                chronometerProvider.stop()
        }
        
        //AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
    }

    /**
     Change current chronometer mode between:
        - Automatic: Starts on stage StartTime automatically
        - Manual: Start when user press start action
     **/
    func onChronometerModePressed() {
        chronometerMode = chronometerMode.nextState
    }

    func onResetTripTotal() {
        delegate?.resetTotalDistanceLocation()
    }

    func onResetTripPartial() {
        delegate?.resetPartialDistanceLocation()
    }

    // MARK: - Private functions -
    private func setTimersObservers() {
        currentTimeProvider.currentTimePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] timeInterval in
                guard timeInterval > 0 else { return }
                self?.onCurrentTimeUpdated(timeInterval)
            }
            .store(in: &cancellablesTimers)

        chronometerProvider.timePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] (state, timeInterval) in
                self?.chronometerTimedInterval = timeInterval ?? 0
                self?.chronometerTimed = timeInterval.formattedTime

                switch state {
                    case .stopped, .initial:
                        self?.delegate?.onChronometerStateChanged(state, timeInterval)

                    case .started:
                        break

                }
            }
            .store(in: &cancellablesTimers)
    }

    private func onCurrentTimeUpdated(_ time: TimeInterval) {
        currentTime = time.formattedFrom1970

        if let stageStartTime, chronometerMode == .automatic {
            manageAutomaticChronometer(stageStarts: stageStartTime,
                                       and: time)
        }
    }

    private func manageAutomaticChronometer(stageStarts: String, and currentTime: TimeInterval) {
        let startTime = stageStarts.toTimeInterval
        if chronometerState == .initial,
           let startTime,
           Int(startTime) == Int(currentTime) {
            onChronometerPressed()
        }
    }
}

extension HeaderNotesRState: NotesLocationDelegate {
    func updateTotalTripMessage(_ distance: Double) {
        if delegate?.isGPSAuthorizated != true {
            totalDistanceMoved = Constants.emptyDistance
        } else if delegate?.isGPSActive != true {
            totalDistanceMoved = .gpsOff
        } else {
            let newStageDistance = (stageDistance - distance)
            if newStageDistance <= stageDistance {
                totalDistanceMoved = newStageDistance < 0 ? 0.formattedGPSDistanceWithoutUnits :
                                                            newStageDistance.formattedGPSDistanceWithoutUnits
            }
        }
    }

    func updatePartialTripMessage(_ distance: Double) {
        if delegate?.isGPSAuthorizated != true {
            partialDistanceMoved = Constants.emptyDistance
        } else if delegate?.isGPSActive != true {
            partialDistanceMoved = .gpsOff
        } else if distance >= 0 {
            partialDistanceMoved = distance.formattedGPSDistanceWithoutUnits
        }
    }
}
