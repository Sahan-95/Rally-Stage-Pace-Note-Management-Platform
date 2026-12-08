// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import StoreKit

@MainActor
class SubscriptionsState: ObservableObject {
    
    // MARK: - PUBLISHED PROPERTIES -
    @Published var showPurchaseSuscriptionAlert = false
}
