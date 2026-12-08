// Copyright ©2023 Rally Solutions. All rights reserved.

import SwiftUI

private struct PopupPresentationKey: EnvironmentKey {
    static var defaultValue: Binding<Bool>? = nil
}

extension EnvironmentValues {
    var popupIsPresented: Binding<Bool>? {
        get { self[PopupPresentationKey.self] }
        set { self[PopupPresentationKey.self] = newValue }
    }
}
