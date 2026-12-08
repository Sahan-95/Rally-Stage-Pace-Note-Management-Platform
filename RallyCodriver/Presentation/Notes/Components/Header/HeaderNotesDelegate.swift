// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

protocol HeaderNotesDelegate: AnyObject {
    func onChangeModePressed(_ mode: NoteModeType)
    func onMagicButtonPressed(show: Bool)
    func onShowToolsSelectorPressed(show: Bool)
    func onGPSPressed(isActive: Bool)
    func manageToolAction(_ tool: any ToolbarItem, currentTool: CanvasTool?)
    func updateTool(type: ToolbarActionType, isActive: Bool)
    func sendMessage(_ bannerData: MessageBannerView.BannerData)

    var isGPSAuthorizated: Bool { get }
    var isGPSActive: Bool { get }

    func resetTotalDistanceLocation()
    func resetPartialDistanceLocation()

    func onChronometerStateChanged(_ state: ChronometerState, _ time: TimeInterval?)
}
