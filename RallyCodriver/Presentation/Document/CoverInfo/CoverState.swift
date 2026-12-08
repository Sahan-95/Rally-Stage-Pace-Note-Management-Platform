// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import Combine

@MainActor
final class CoverState: ObservableObject {
    // MARK: - Dependencies Injection
    @Injected private var getDocumentDataUseCase: GetDocumentDataUseCaseProtocol

    // MARK: - Published properties
    @Published var showMessageBanner: Bool = false
    @Published var showPopup: Bool = false
    @Published var showSplitsSelector = false
    @Published var isCreateDocumentEnable = false
    @Published var isAddStageRunEnable = true
    @Published var isStartNotesEnable = false
    @Published var stageRunsInfo: [StageRunViewData] = []
    @Published var splitsToCompareSelected: SplitsToCompare?

    // MARK: - Public properties
    var messageBannerData: MessageBannerView.BannerData?
    var popupType: PopupType?
    var stageTypeSelected: StageType?
    var distanceUnitType: DistanceUnitType
    var splitsData: SplitData?
    var isSplitsActionAvailable: Bool {
        splitsData?.finishSplit?.times.isNotEmpty == true || (splitsData?.noteSplits.isNotEmpty == true && splitsData?.noteSplits.contains(where: { $0.times.isNotEmpty }) == true)
    }

    var availableSplits: [SplitsToCompare] {
        switch splitsToCompareType {
            case .currentDocument:
                return currentDocumentSplits

            case .otherDocument:
                return splitsToCompareFromOtherDocument ?? []
        }
    }

    var isDeleteSplitAvailable: Bool {
        splitsToCompareType == .currentDocument
    }

    // MARK: - Private properties
    private var stageData: StageData
    private var stageFilename: String = ""
    private let maxSSRunsCount = 6
    private let maxSDRunsCount = 2
    private var splitsToCompareType: SplitsToCompareType = .currentDocument
    private var splitsToCompareFromOtherDocument: [SplitsToCompare]?

    private enum SplitsToCompareType {
        case currentDocument
        case otherDocument
    }

    private var specialStageName: String {
        if let firstSpecialStageRun = stageRunsInfo.first(where: { $0.name.isNotEmpty } ) {
            return firstSpecialStageRun.name
        } else {
            return stageFilename
        }
    }

    private var specialStageNextNumRun: String {
        if let firstSpecialStageRun = stageRunsInfo.last(where: { $0.num.intValue != nil }) {
            return "\((firstSpecialStageRun.num.intValue ?? 0) + 1)"
        } else {
            return "\(1)"
        }
    }

    private var canAddMoreSSRuns: Bool {
        stageTypeSelected == .specialStage && stageRunsInfo.count < maxSSRunsCount
    }

    private var canAddMoreSDRuns: Bool {
        stageTypeSelected == .shakedown && stageRunsInfo.count < maxSDRunsCount
    }

    private var defaultShakedownRunSD: StageRunViewData {
        .init(id: UUID(),
              num: Constants.stageRunShakedownNum,
              time: Date().formattedShortTime,
              name: .shakedown,
              needLights: !Date().isDuringDaytime,
              distance: stageData.distance?.formattedDistanceWithoutUnits ?? "",
              isSelected: false)
    }

    private var defaultShakedownRunQS: StageRunViewData {
        .init(id: UUID(),
              num: Constants.stageRunShakedownQualifyingNum,
              time: Date().formattedShortTime,
              name: .qualifying,
              needLights: !Date().isDuringDaytime,
              distance: stageData.distance?.formattedDistanceWithoutUnits ?? "",
              isSelected: false)
    }

    private var currentDocumentSplits: [SplitsToCompare] {
        map(splitsData)
    }

    // MARK: - Initialize -
    init(stageData: StageData,
         splitsData: SplitData?,
         distanceUnit: DistanceUnitType) {
        self.stageData = stageData
        self.splitsData = splitsData
        distanceUnitType = distanceUnit
        configureInitData(for: stageData)
    }
    
    func initDefaultSelectSplitToCompare() {
        if ((splitsToCompareSelected == nil) && availableSplits.isNotEmpty) {
            onSelectSplitToCompare(availableSplits.first)
        }
    }
    
    // MARK: - Public functions -
    func areAllStagesValid() -> Bool {
        areValidAll(stages: stageRunsInfo)
    }

    func update(stageFilename: String,
                stageData: StageData,
                splitsData: SplitData?) {
        self.stageFilename = stageFilename
        self.stageData = stageData
        self.splitsData = splitsData

        stageTypeSelected = stageData.coverData?.type
        configureInitData(for: stageData)
    }

    func onSelectStageRun(_ info: StageRunViewData) {
        stageRunsInfo.forEach {
            $0.isSelected = $0.id == info.id
        }

        updateActionsState()
    }

    func onAddStageRun() {
        switch stageTypeSelected {
            case .specialStage:
                addSpecialStageRun()

            case .shakedown:
                addShakedownRun()

            default:
                break
        }

        updateActionsState()
    }

    func onRemoveStageRun(_ stageRun: StageRunViewData) {
        stageRunsInfo.removeAll {
            $0.id == stageRun.id
        }

        if stageRun.isSelected, let firstSSRun = stageRunsInfo.first {
            onSelectStageRun(firstSSRun)
        }

        updateActionsState()
    }

    func onStageRunModified() {
        updateActionsState()
    }

    func stageRunsData() -> [StageRunData] {
        stageRunsInfo.compactMap {
            map(stage: $0)
        }
    }

    func stageRunSelected() -> StageRunData? {
        guard let stageRunViewCell = stageRunsInfo.first(where: { $0.isSelected }) else { return nil }
        return map(stage: stageRunViewCell)
    }

    func onStageTypeSelected(for stageType: StageType) {
        stageTypeSelected = stageType
    }

    func onCompareSplitsPressed() {
        if isSplitsActionAvailable {
            splitsToCompareType = .currentDocument
            showSplitsSelector = true
        }
    }

    func onSearchSplitsToCompare() {
        showPopup(.selectSplitsFromDocument)
    }

    func onSearchSplitsToCompareConfirm(_ documentSelected: (any ArchiveProtocol)?) {
        splitsToCompareType = .otherDocument

        Task { [weak self] in
            defer { self?.showPopup = false }
            if let url = documentSelected?.url {
                let loadedDocument = await self?.getDocumentDataUseCase.document(for: url)
                self?.splitsToCompareFromOtherDocument = self?.map(loadedDocument?.noteData?.splits) ?? []
                self?.showSplitsSelector = true
            }
        }
    }

    func unSelectSplitToCompare() {
        splitsToCompareSelected = nil
    }

    func onSelectSplitToCompare(_ split: SplitsToCompare?) {
        splitsToCompareSelected = split
        showSplitsSelector = false
    }
    
    func onCancelSplitToCompare() {
        showSplitsSelector = false
    }
    
    func onRefreshSplitToCompare(_ split: SplitsToCompare?) {
        splitsToCompareSelected = nil
        splitsToCompareSelected = split
    }

    func onUnselectSplitTimes() {
        unSelectSplitToCompare()
    }
    
    func onDeleteSplitTimes(_ split: SplitsToCompare?) { // aqui
        guard let splitToRemove = split, var splitsData else { return }

        splitsData.finishSplit?.times.removeAll {
            $0.timedDate == splitToRemove.runDate
        }

        splitsData.noteSplits = splitsData.noteSplits.map { split in
            var newSplit = split
            newSplit.times.removeAll { $0.timedDate == splitToRemove.runDate }
            return newSplit
        }

        self.splitsData = splitsData

        if let selectedSplit = splitsToCompareSelected, selectedSplit.runDate == splitToRemove.runDate {
            unSelectSplitToCompare()
        }
        
        // Hide and show again to refresh splits list
        showSplitsSelector.toggle()
        showSplitsSelector.toggle()
    }
    
    func onEditSplitFinishTime(_ split: SplitsToCompare?,
                               finishTime: Double) {
        guard let splitToUpdate = split, var splitsData else { return }

        if let index = splitsData.finishSplit?.times.firstIndex(where: {$0.timedDate == splitToUpdate.runDate}) {
            splitsData.finishSplit?.times[index].time = finishTime
        }
        
        self.splitsData = splitsData

        if let index = availableSplits.firstIndex(where: {$0.runDate == splitToUpdate.runDate}) {
            onRefreshSplitToCompare(availableSplits[index])
        }
        
        // Hide and show again to refresh splits list
        showSplitsSelector.toggle()
        showSplitsSelector.toggle()
    }

    // MARK: - Private functions -
    private func configureInitData(for stageData: StageData) {
        switch stageData.coverData?.type {
            case .specialStage: configureSpecialStage(stageData)
            case .shakedown: configureShakedown(stageData)
            default: break
        }

        updateActionsState()
    }

    private func configureShakedown(_ stageData: StageData) {
        let previousSelectedId = stageRunSelected()?.id
        stageRunsInfo = stageData.coverData?.stageRuns.compactMap {
            map(stage: $0, selectedId: previousSelectedId)
        } ?? []

        if stageRunsInfo.isEmpty {
            stageRunsInfo.append(contentsOf: [
                defaultShakedownRunSD,
                defaultShakedownRunQS
            ])
            stageRunsInfo.first?.isSelected = true
        }

        if previousSelectedId == nil {
            stageRunsInfo.first?.isSelected = true
        }
    }

    private func configureSpecialStage(_ stageData: StageData) {
        let previousSelectedId = stageRunSelected()?.id
        stageRunsInfo = stageData.coverData?.stageRuns.compactMap {
            map(stage: $0, selectedId: previousSelectedId)
        } ?? []

        if stageRunsInfo.isEmpty {
            specialStageAddEmpty()
        }

        if previousSelectedId == nil {
            stageRunsInfo.first?.isSelected = true
        }
    }

    private func addSpecialStageRun() {
        if canAddMoreSSRuns {
            if areValidAll(stages: stageRunsInfo) {
                specialStageAddEmpty()
            } else {
                showMessage(.init(title: .msgInvalidDataTitle,
                                  detail: .msgInvalidData,
                                  type: .error))
            }
        }
    }

    private func addShakedownRun() {
        if canAddMoreSDRuns {
            if areValidAll(stages: stageRunsInfo) {
                shakedownAddNew()
            } else {
                showMessage(.init(title: .msgInvalidDataTitle,
                                  detail: .msgInvalidData,
                                  type: .error))
            }
        }
    }

    private func specialStageAddEmpty() {
        stageRunsInfo.append(.init(id: UUID(),
                                   num: specialStageNextNumRun,
                                   time: Date().formattedShortTime,
                                   name: specialStageName,
                                   needLights: !Date().isDuringDaytime,
                                   distance: stageData.distance?.formattedDistanceWithoutUnits ?? "",
                                   isSelected: stageRunsInfo.isEmpty))
    }

    private func shakedownAddNew() {
        if stageRunsInfo.isEmpty {
            stageRunsInfo.append(defaultShakedownRunSD)
        } else if stageRunsInfo.first(where: { $0.num == Constants.stageRunShakedownNum }) != nil {
            stageRunsInfo.append(defaultShakedownRunQS)
        } else if stageRunsInfo.first(where: { $0.num == Constants.stageRunShakedownQualifyingNum }) != nil {
            stageRunsInfo.insert(defaultShakedownRunSD, at: 0)
        }
    }

    private func areValidAll(stages: [StageRunViewData]) -> Bool {
        switch stageTypeSelected {
            case .specialStage, .shakedown:
                return (stages.isEmpty || stages.allSatisfy { areValid(stage: $0) })

            default: return true
        }
    }

    private func areValid(stage: StageRunViewData) -> Bool {
        stage.num.isNotEmpty &&
        map(time: stage.time) != nil &&
        stage.name.isNotEmpty &&
        (stage.distance.isNotEmpty && stage.distance.mapToDistance != nil)
    }

    private func updateActionsState() {
        switch stageData.coverData?.type {
            case .specialStage:
                isAddStageRunEnable = stageRunsInfo.isEmpty || ((stageRunsInfo.count < maxSSRunsCount) && areValidAll(stages: stageRunsInfo))
                isStartNotesEnable = stageRunsInfo.isNotEmpty && ((stageRunsInfo.count < maxSSRunsCount) && areValidAll(stages: stageRunsInfo))

            case .shakedown:
                isAddStageRunEnable = stageRunsInfo.isEmpty || ((stageRunsInfo.count < maxSDRunsCount) && areValidAll(stages: stageRunsInfo))
                isStartNotesEnable = stageRunsInfo.isNotEmpty && areValidAll(stages: stageRunsInfo)

            case .notebook, .test:
                isStartNotesEnable = true

            default:
                isStartNotesEnable = false
        }
    }

    private func showMessage(_ data: MessageBannerView.BannerData) {
        messageBannerData = data
        showMessageBanner = true
    }

    private func showPopup(_ type: PopupType) {
        popupType = type
        showPopup = true
    }

    // MARK: - MAPPERS
    private func map(stage: StageRunData, selectedId: UUID?) -> StageRunViewData {
        .init(id: stage.id,
              num: stage.num ?? "",
              time: stage.time?.toFormattedShortTime ?? "",
              name: stage.name,
              needLights: stage.needLights ?? false,
              distance: stage.distance.formattedDistanceWithoutUnits,
              isSelected: stage.id == selectedId)
    }

    private func map(stage: StageRunViewData) -> StageRunData? {
        guard let startTime = map(time: stage.time),
              stage.name.isNotEmpty,
              let distance = stage.distance.mapToDistance  else { return nil }

        return .init(id: stage.id,
                     num: stage.num,
                     time: startTime,
                     name: stage.name,
                     needLights: stage.needLights,
                     distance: distance)
    }
    
    private func map(time: String) -> StartTime? {
        let normalizedTime = normalizeTimeString(time)
        
        let dateFormatter12Hour = DateFormatter()
        dateFormatter12Hour.dateFormat = "h:mm a"
        dateFormatter12Hour.locale = Locale(identifier: "en_US_POSIX")
        
        let dateFormatter24Hour = DateFormatter()
        dateFormatter24Hour.dateFormat = "HH:mm"
        dateFormatter24Hour.locale = Locale(identifier: "en_US_POSIX")
        
        var date: Date?
        
        if let parsedDate = dateFormatter12Hour.date(from: normalizedTime) {
            date = parsedDate
        } else if let parsedDate = dateFormatter24Hour.date(from: normalizedTime) {
            date = parsedDate
        } else {
            return nil  // No se pudo parsear la fecha
        }
        
        let time24Hour = dateFormatter24Hour.string(from: date!)
        let timeFormatted = time24Hour.components(separatedBy: ":")
        
        guard let hours = timeFormatted[safe: 0]?.intValue,
              let minutes = timeFormatted[safe: 1]?.intValue else {
            return nil
        }
        
        return .init(hours: hours, minutes: minutes, seconds: 0)
    }
    
    private func normalizeTimeString(_ time: String) -> String {
        var normalizedTime = time.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Reemplazar cualquier espacio no estándar con un espacio estándar
        normalizedTime = normalizedTime.replacingOccurrences(of: "\u{202F}", with: " ")
        normalizedTime = normalizedTime.replacingOccurrences(of: "\u{00A0}", with: " ")
        
        // Reemplazar "p. m." y "a. m." con "PM" y "AM" respectivamente
        normalizedTime = normalizedTime.replacingOccurrences(of: "p. m.", with: "PM")
        normalizedTime = normalizedTime.replacingOccurrences(of: "a. m.", with: "AM")
        
        return normalizedTime
    }

    private func map(_ splitsData: SplitData?) -> [SplitsToCompare] {
        guard let splitsData else { return [] }
        var splitsTimes: [Date: [(number: Int, time: Double?)]] = .init()

        var emptySplitTime: SplitTime! = SplitTime()
        emptySplitTime.time = nil

        if splitsData.finishSplit != nil && ((splitsData.finishSplit?.times.isNotEmpty) != nil) {
            splitsData.finishSplit?.times.forEach {
                if splitsTimes[$0.timedDate] == nil {
                    splitsTimes[$0.timedDate] = []
                }
                splitsTimes[$0.timedDate]?.append((0, emptySplitTime.time))
            }
        }

        if splitsData.noteSplits.isNotEmpty {
            splitsData.noteSplits.forEach { split in
                // Si tenemos splits, pero no hay tiempos para ninguno
                if split.times.isEmpty {
                    if splitsData.finishSplit != nil && ((splitsData.finishSplit?.times.isNotEmpty) != nil) {
                        splitsData.finishSplit?.times.forEach {
                            if splitsTimes[$0.timedDate] == nil {
                                splitsTimes[$0.timedDate] = []
                            }
                            splitsTimes[$0.timedDate]?.append((split.number, emptySplitTime.time))
                        }
                    }
                }
                // Si tenemos splits con tiempos
                else {
                    split.times.forEach {
                        if splitsTimes[$0.timedDate] == nil {
                            splitsTimes[$0.timedDate] = []
                        }
                        splitsTimes[$0.timedDate]?.append((split.number, $0.time))
                    }
                }
            }
        }

        return splitsTimes.map { splits in
            // Get finish split time if exists for current split time date
            let finishTime = splitsData.finishSplit?.times.first { $0.timedDate.compare(splits.key) == .orderedSame }?.time

            return .init(
                runDate: splits.key,
                finishTime: finishTime,
                splits: splitsData.noteSplits.map { split in
                    .init(
                        number: split.number,
                        time: splits.value.first { $0.number == split.number }?.time
                    )
                }
            )
        }.sorted {
            $0.runDate.compare($1.runDate) == .orderedDescending
        }
    }
}

