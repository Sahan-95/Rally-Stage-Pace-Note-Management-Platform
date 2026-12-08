// Copyright ©2023 Rally Solutions. All rights reserved.

import Foundation

final class DataValidationsRepository: DataValidationsRepositoryProtocol {
    @Injected var jsonDataSourceProtocol: JsonDataSourceProtocol

    var emailValidations = [DataValidation]()
    var passwordValidations = [DataValidation]()

    private let passwordValidationsData = "password_validations"
    private var emailValidationsData = "(?:[\\p{L}0-9!#$%\\&'*+/=?\\^_`{|}~-]+(?:\\.[\\p{L}0-9!#$%\\&'*+/=?\\^_`{|}~-]+)*|\"(?:[\\x01-\\x08\\x0b\\x0c\\x0e-\\x1f\\x21\\x23-\\x5b\\x5d-\\x7f]|\\\\[\\x01-\\x09\\x0b\\x0c\\x0e-\\x7f])*\")@(?:(?:[\\p{L}0-9](?:[a-z0-9-]*[\\p{L}0-9])?\\.)+[\\p{L}0-9](?:[\\p{L}0-9-]*[\\p{L}0-9])?|\\[(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?|[\\p{L}0-9-]*[\\p{L}0-9]:(?:[\\x01-\\x08\\x0b\\x0c\\x0e-\\x1f\\x21-\\x5a\\x53-\\x7f]|\\\\[\\x01-\\x09\\x0b\\x0c\\x0e-\\x7f])+)\\])"

    
    func loadEmailValidations() async -> [DataValidation] {
        if emailValidations.isEmpty {
            emailValidations = [DataValidation(id: 0,
                                               type: .email,
                                               description: .validationEmailFormat,
                                               validation: emailValidationsData,
                                               state: .pending)]
        }

        return emailValidations
    }

    func loadPasswordValidations() async -> [DataValidation] {
        if passwordValidations.isEmpty {
            passwordValidations = jsonDataSourceProtocol.load(passwordValidationsData) ?? []
        }

        return passwordValidations
    }
}
