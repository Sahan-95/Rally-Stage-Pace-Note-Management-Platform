// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation
import SwiftUI

struct CodriverProfileData: Codable, Equatable {
    var name: String?
    var lastName: String?
    var nickname: String?
    var birthDate: Date?
    var imageURL: URL?
}
