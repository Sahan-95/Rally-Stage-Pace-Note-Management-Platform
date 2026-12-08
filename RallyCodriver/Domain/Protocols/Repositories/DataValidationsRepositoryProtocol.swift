// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

protocol DataValidationsRepositoryProtocol {
    var emailValidations: [DataValidation] { get }
    var passwordValidations: [DataValidation] { get }

    func loadEmailValidations() async -> [DataValidation]
    func loadPasswordValidations() async -> [DataValidation]
}
