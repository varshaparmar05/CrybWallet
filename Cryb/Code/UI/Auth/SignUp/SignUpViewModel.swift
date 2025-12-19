//
//  SignUpViewModel.swift
//  Cryb
//
//  Created by Yagnik Suthar on 08/02/22.
//

import Combine
import Foundation
import SwiftUI

enum ValidationResult: Equatable {
	case valid
	case invalid(String)
}

final class SignUpViewModel: ObservableObject {
	@Published var firstName: String = "" {
		didSet {
			optionalAwareValidation(
				validator: validateFirstName,
				currentValidation: \.firstNameValidation
			)
		}
	}

	@Published var email: String = "" {
		didSet {
			optionalAwareValidation(
				validator: validateEmail,
				currentValidation: \.emailValidation
			)
		}
	}

	@Published var password: String = "" {
		didSet {
			optionalAwareValidation(
				validator: validatePassword,
				currentValidation: \.passwordValidation
			)
		}
	}

	@Published var firstNameValidation: ValidationResult?
	@Published var emailValidation: ValidationResult?
	@Published var passwordValidation: ValidationResult?
	@Published var isLoading: Bool = false
	@Published var isErrorPresented: Bool = false
	@Published var error: SignUpError? {
		didSet {
			isErrorPresented = error != nil
		}
	}

	private var subscriptions = Set<AnyCancellable>()

	private let onSignUp: () -> Void
	private var userStore: UserStore
	private var signUpCancellable: AnyCancellable?

	init(userStore: UserStore, onSignUp: @escaping () -> Void) {
		self.userStore = userStore
		self.onSignUp = onSignUp
	}

	func submit() {
		firstNameValidation = validateFirstName()
		emailValidation = validateEmail()
		passwordValidation = validatePassword()

		if isFormValid {
			isLoading = true
			userStore.register(
				request:
				SignUpRequest(
					firstName: firstName,
					email: email,
					password: password
				), onError: { [weak self] error in
					self?.isLoading = false
					self?.handleError(error)
				}, onSuccess: { [weak self] user in
					self?.isLoading = false
					self?.onSignUp()
				}
			)
		}
	}

	private func handleError(_ error: SignUpError) {
		switch error {
		case .networkError:
			self.error = error
		case let .validation(validation):
			if let passwordError = validation.passwordValidation {
				passwordValidation = .invalid(passwordError)
			}
			if let emailError = validation.emailValidation {
				emailValidation = .invalid(emailError)
			}
		}
	}

	func imageUpdated() {
		// FIXME: - -- Check if there is need for specific size error
	}
}

// MARK: - Validations

extension SignUpViewModel: EmailFieldValidator {}
extension SignUpViewModel: PasswordFieldValidator {}
extension SignUpViewModel: PropertyValidating {}

protocol EmailFieldValidator: AnyObject {
	var email: String { get }
	var emailValidation: ValidationResult? { get set }
}

protocol PasswordFieldValidator: AnyObject {
	var password: String { get }
	var passwordValidation: ValidationResult? { get set }
}

extension EmailFieldValidator {
	func validateEmail() -> ValidationResult {
		if email.count > 100 {
			return .invalid("Wrong length")
		} else {
			return email.isValidEmail ? .valid : .invalid("Wrong format")
		}
	}
}

extension PasswordFieldValidator {
	func validatePassword() -> ValidationResult {
		if password.count < 6 {
			return .invalid("Must be 6+ Characters long")
		} else {
			return .valid
		}
	}
}

extension SignUpViewModel {
	func validateFirstName() -> ValidationResult {
		validateNotEmpty(firstName)
	}

	private func validateNotEmpty(_ value: String) -> ValidationResult {
		if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
			return .invalid("Must be not empty")
		}
		return .valid
	}

	var isFormValid: Bool {
		[emailValidation, passwordValidation, firstNameValidation].allSatisfy {
			$0 == .valid
		}
	}
}
