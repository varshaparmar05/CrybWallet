//
//  SingupError.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Foundation
import Networking

// MARK: - SignUpError

public enum SignUpError: LocalizedError {
	case validation(validation: SignUpValidation)
	case networkError(Error)

	public var errorDescription: String? {
		switch self {
		case let .networkError(error):
			return "Network error: \(error.localizedDescription)"
		case let .validation(validation):
			let validate = [
				validation.firstNameValidation ?? "",
				validation.lastNameValidation ?? "",
				validation.emailValidation ?? "",
				validation.passwordValidation ?? ""
			]
			let string = validate.joined(separator: ", ")
			return string
		}
	}
}

public struct SignUpValidation {
	public var firstNameValidation: String?
	public var lastNameValidation: String?
	public var emailValidation: String?
	public var passwordValidation: String?
}

extension Error {
	func toSignUpError() -> SignUpError {
		if let networkingError = self as? NetworkingError {
			if networkingError.code == NetworkingError.Status.badRequest.rawValue {
				if let errorsSet = networkingError.toErrorsSet() {
					var validationResult = SignUpValidation()
					for error in errorsSet.errors {
						switch (error.field, error.message) {
						case ("first_name", _):
							validationResult.firstNameValidation = error.message
						case ("last_name", _):
							validationResult.lastNameValidation = error.message
						case ("email", _):
							validationResult.emailValidation = error.message
						case ("password", _):
							validationResult.passwordValidation = error.message
						case let (_, message):
							if !message.isEmpty {
								return .networkError(CommonNetworkError(message))
							}
						}
					}
					return .validation(validation: validationResult)
				}
			}
		}
		return .networkError(self)
	}
}

// MARK: - SignInError

public enum SignInError: LocalizedError {
	case wrongCredentials
	case networkError(Error)

	public var errorDescription: String? {
		switch self {
		case let .networkError(error):
			return "Network error: \(error.localizedDescription)"
		case .wrongCredentials:
			return "Check your email or password"
		}
	}
}

extension Error {
	func toSignInError() -> SignInError {
		if let networkingError = self as? NetworkingError {
			if networkingError.code == NetworkingError.Status.badRequest.rawValue {
				if let jsonError = networkingError.jsonPayload as? [String: Any],
				   jsonError["error_type"] as? String == "WrongArguments" {
					return SignInError.wrongCredentials
				}
			}
		}
		return .networkError(self)
	}
}

// MARK: - Save currency validation
public enum SaveCurrencyError: LocalizedError {
    case networkError(Error)

    public var errorDescription: String? {
        switch self {
        case let .networkError(error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
extension Error {
    func toSaveCurrencyError() -> SaveCurrencyError {        
        return .networkError(self)
    }
}
// MARK: - PasswordRecoveryValidation

public enum PasswordRecoveryError: LocalizedError {
	case validation(validation: PasswordRecoveryValidation)
	case networkError(Error)

	public var errorDescription: String? {
		switch self {
		case let .networkError(error):
			return "Network error: \(error.localizedDescription)"
		case let .validation(validation):
			return [
				validation.emailValidation ?? "",
				validation.passwordValidation ?? ""
			]
			.joined(separator: ", ")
		}
	}
}

public struct PasswordRecoveryValidation {
	public var emailValidation: String?
	public var passwordValidation: String?
}

extension Error {
	func toPasswordRecoveryError() -> PasswordRecoveryError {
		if let networkingError = self as? NetworkingError {
			if networkingError.code == NetworkingError.Status.badRequest.rawValue {
				if let errorsSet = networkingError.toErrorsSet() {
					var validationResult = PasswordRecoveryValidation()
					for error in errorsSet.errors {
						switch (error.field, error.message) {
						case ("new_password", _):
							validationResult.passwordValidation = error.message
						case ("email", _):
							validationResult.emailValidation = error.message
						case let (_, message):
							if !message.isEmpty {
								return .networkError(CommonNetworkError(message))
							}
						}
					}
					return .validation(validation: validationResult)
				}
			}
		}
		return .networkError(self)
	}
}

public struct UserNameValidation {
	public var userNameValidation: String?
}

public enum UserNameError: LocalizedError {
	case validation(validation: UserNameValidation)
	case networkError(Error)

	public var errorDescription: String? {
		switch self {
		case let .networkError(error):
			return "Network error: \(error.localizedDescription)"
		case let .validation(validation):
			return validation.userNameValidation ?? ""
		}
	}
}

extension Error {
	func toUserNameError() -> UserNameError {
		if let networkingError = self as? NetworkingError {
			if networkingError.code == NetworkingError.Status.badRequest.rawValue {
				if let errorsSet = networkingError.toErrorsSet() {
					var validationResult = UserNameValidation()
					for error in errorsSet.errors {
						switch (error.field, error.message) {
						case ("username", _):
							validationResult.userNameValidation = error.message
						case let (_, message):
							if !message.isEmpty {
								return .networkError(CommonNetworkError(message))
							}
						}
					}
					return .validation(validation: validationResult)
				}
			}
		}
		return .networkError(self)
	}
}

public struct ChangePasswordValidation {
	public var currentPassword: String?
	public var newPassword: String?
}

public enum ChangePasswordError: LocalizedError {
	case validation(validation: ChangePasswordValidation)
	case networkError(Error)
}

extension Error {
	func toChangePasswordError() -> ChangePasswordError {
		if let networkingError = self as? NetworkingError {
			if networkingError.code == NetworkingError.Status.badRequest.rawValue {
				if let errorsSet = networkingError.toErrorsSet() {
					var validationResult = ChangePasswordValidation()
					for error in errorsSet.errors {
						switch (error.field, error.message) {
						case ("current_password", _):
							validationResult.currentPassword = error.message
						case ("new_password", _):
							validationResult.newPassword = error.message
						case let (_, message):
							if !message.isEmpty {
								return .networkError(CommonNetworkError(message))
							}
						}
					}
					return .validation(validation: validationResult)
				}
			}
		}
		return .networkError(self)
	}
}
// MARK: - ContactUSValidation

public enum ContactUSError: LocalizedError {
    case validation(validation: ContactUSValidation)
    case networkError(Error)

    public var errorDescription: String? {
        switch self {
        case let .networkError(error):
            return "Network error: \(error.localizedDescription)"
        case let .validation(validation):
            return [
                validation.subject ?? "",
                validation.message ?? ""
            ]
            .joined(separator: ", ")
        }
    }
}

public struct ContactUSValidation {
    public var subject: String?
    public var message: String?
}

extension Error {
    func contactUSError() -> ContactUSError {
        if let networkingError = self as? NetworkingError {
            if networkingError.code == NetworkingError.Status.badRequest.rawValue {
                if let errorsSet = networkingError.toErrorsSet() {
                    var validationResult = ContactUSValidation()
                    for error in errorsSet.errors {
                        switch (error.field, error.message) {
                        case ("subject", _):
                            validationResult.subject = error.message
                        case ("message", _):
                            validationResult.message = error.message
                        case let (_, message):
                            if !message.isEmpty {
                                return .networkError(CommonNetworkError(message))
                            }
                        }
                    }
                    return .validation(validation: validationResult)
                }
            }
        }
        return .networkError(self)
    }
}
