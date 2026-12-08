// Copyright ©2023 Rally Solutions. All rights reserved.

import UIKit

protocol ApplicationProtocol {
    func open(_ url: URL) async
    func open(_ url: URL, options: [UIApplication.OpenExternalURLOptionsKey : Any]) async -> Bool
    func canOpenURL(_ url: URL) -> Bool
    @discardableResult
    func sendAction(_ action: Selector, to target: Any?, from sender: Any?, for event: UIEvent?) -> Bool
    func dismissKeyboard()
}

extension ApplicationProtocol {
    func open(_ url: URL) async {
        if canOpenURL(url) {
            _ = await open(url, options: [:])
        }
    }
}

extension UIApplication: ApplicationProtocol {
    func dismissKeyboard() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
