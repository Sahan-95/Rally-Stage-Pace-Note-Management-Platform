// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI
import PencilKit
import Combine

class HeaderNotesNState: ObservableObject {
    // MARK: Published properties
    @Published var partialDistanceMoved: String = Constants.zeroDistance
    @Published var totalDistanceMoved: String = Constants.zeroDistance

    // MARK: Public properties
    weak var delegate: HeaderNotesDelegate? = nil


    // MARK: - Public functions -
    func updateToolbarItemPressed(_ toolbarItem: any ToolbarItem) {
        guard let item = toolbarItem as? ToolbarAction,
              item.type == .gps else { return }

        updateTotalTripMessage(0)
        updatePartialTripMessage(0)
    }

    func onResetTripTotal() {
        delegate?.resetTotalDistanceLocation()
    }

    func onEditTripTotal() {
    }
    
    func onResetTripPartial() {
        delegate?.resetPartialDistanceLocation()
    }
}

extension HeaderNotesNState: NotesLocationDelegate {
    func updateTotalTripMessage(_ distance: Double) {
        if delegate?.isGPSAuthorizated != true {
            totalDistanceMoved = Constants.emptyDistance
        } else if delegate?.isGPSActive != true {
            totalDistanceMoved = String.gpsOff
        } else {
            totalDistanceMoved = distance < 0 ? 0.formattedGPSDistanceWithoutUnits :
            distance.formattedGPSDistanceWithoutUnits
        }
    }

    func updatePartialTripMessage(_ distance: Double) {
        if delegate?.isGPSAuthorizated != true {
            partialDistanceMoved = Constants.emptyDistance
        } else if delegate?.isGPSActive != true {
            partialDistanceMoved = String.gpsOff
        } else {
            partialDistanceMoved = distance < 0 ? 0.formattedGPSDistanceWithoutUnits :
            distance.formattedGPSDistanceWithoutUnits
        }
    }
}
