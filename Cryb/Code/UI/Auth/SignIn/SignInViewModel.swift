//
//  SignInViewModel.swift
//  Cryb
//
//  Created by Yagnik Suthar on 08/02/22.
//

import Combine
import Foundation

final class SignInViewModel: ObservableObject {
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

	@Published var emailValidation: ValidationResult?
	@Published var passwordValidation: ValidationResult?
	@Published var isLoading: Bool = false
	@Published var isErrorPresented: Bool = false
	@Published var error: SignInError? {
		didSet {
			isErrorPresented = error != nil
		}
	}

//	private var component: OnBoardingComponent
	private var signInCancellable: AnyCancellable?
	private var userStore: UserStore

	init(userStore: UserStore) {
		self.userStore = userStore
	}

	func submit() {
		emailValidation = validateEmail()
		passwordValidation = validatePassword()

		if isFormValid {
			isLoading = true
			userStore.login(request: SignInRequest(email: email, password: password), onError: { [weak self] error in
				self?.handleError(error)
				self?.isLoading = false
			}, onSuccess: { [weak self] user in
				self?.isLoading = false
			})
		}
	}

	private func handleError(_ error: SignInError) {
		self.error = error
	}
}

// MARK: - Validations

extension SignInViewModel: EmailFieldValidator {}
extension SignInViewModel: PasswordFieldValidator {}
extension SignInViewModel: PropertyValidating {}

extension SignInViewModel {
	var isFormValid: Bool {
		[emailValidation, passwordValidation].allSatisfy {
			$0 == .valid
		}
	}
}
