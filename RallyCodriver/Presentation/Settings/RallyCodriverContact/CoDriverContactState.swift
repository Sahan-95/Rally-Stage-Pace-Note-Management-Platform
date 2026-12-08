// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

@MainActor
class CodriverContactState: ObservableObject {
    @State private var isShowingMailView = false
    
    // MARK: - Published properties
    @Published var contactOptionSelected: ContactOptions?
    @Published var name: String = ""
    @Published var phone: String = ""

    private var navigationRouter: NavigationRouter?

    // MARK: - Public functions
    func onViewAppear(router: NavigationRouter) {
        navigationRouter = router
    }

    func onBack() {
        navigationRouter?.back()
    }
    
    func onSelectedContactOption(_ option: ContactOptions) {
        switch option {
            case .userManual:
                onUserManualPressed()

            case .privacyPolicy:
                onPoliticsPressed()

            case .legalTermns:
                onLegalTextPressed()
                
            case .sendEmail:
                onSendMailPressed()
        }
    }
    
    func isSelectedOption(_ option: ContactOptions) -> Bool {
        contactOptionSelected == option
    }

    func onRallyCodriverWebPressed() {
        openRallyCodriverWeb()
    }

    func onUserManualPressed() {
        openUserManual()
    }
    
    func onPoliticsPressed() {
        openPolitics()
    }
    
    func onLegalTextPressed() {
        openLegalText()
    }
    
    func onSendMailPressed() {
        openEmail()
    }

    // MARK: - Private functions
    private func openRallyCodriverWeb() {
        if let url = URL(string: "\(Constants.webCodriverApp)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }

    private func openUserManual() {
        if let url = URL(string: "\(Constants.webCodriverAppManual)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    private func openPolitics() {
        if let url = URL(string: "\(Constants.webCodriverAppPrivacy)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    private func openLegalText() {
        if let url = URL(string: "\(Constants.webCodriverAppLegalTermns)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    private func openEmail() {
        if let url = URL(string: "mailto:\(Constants.emailCodriverContact)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
}
