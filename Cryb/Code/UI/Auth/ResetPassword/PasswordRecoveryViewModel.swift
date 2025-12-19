//
//  ResetPasswordViewModel.swift
//  Cryb
//
//  Created by Yagnik Suthar on 10/02/22.
//

import Combine
import Foundation

enum PasswordRecoveryState: Equatable {
	case enterEmail, confirmation, passwordChange
}

final class PasswordRecoveryViewModel: ObservableObject {
	@Published var state: PasswordRecoveryState = .enterEmail
	@Published var popView: Bool = false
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

	@Published var passwordConfirmation: String = "" {
		didSet {
			optionalAwareValidation(
				validator: validatePasswordConfirmation,
				currentValidation: \.confirmationPasswordValidation
			)
		}
	}

	@Published var emailValidation: ValidationResult?
	@Published var passwordValidation: ValidationResult?
	@Published var confirmationPasswordValidation: ValidationResult?
	@Published var isLoading: Bool = false
	@Published var isErrorPresented: Bool = false
	@Published var error: PasswordRecoveryError? {
		didSet {
			isErrorPresented = error != nil
		}
	}

	@Published var canResend: Bool = false
	private var actionCancellable: AnyCancellable?
	private var timerCancellable: AnyCancellable?
	private var tokenCancellable: AnyCancellable?
	private let resendCodeTimeout: TimeInterval = 10
	private var userStore: UserStore

	var receivedToken: String?

	init(userStore: UserStore, shouldResetPassword: Bool, token: String?) {
		self.userStore = userStore
		state = shouldResetPassword ? .passwordChange : .enterEmail
		receivedToken = token
	}

	private func handleError(_ error: PasswordRecoveryError) {
		switch error {
		case .networkError:
			self.error = error
		case let .validation(validation):
			if let emailIssue = validation.emailValidation {
				emailValidation = .invalid(emailIssue)
			}
			if let passwordIssue = validation.passwordValidation {
				passwordValidation = .invalid(passwordIssue)
			}
		}
	}
}

// MARK: - Enter email (PasswordRecoveryStage.enterEmail)

extension PasswordRecoveryViewModel {
	func sendCode() {
		if validateEmail() == .valid {
			isLoading = true
			userStore.requestPasswordReset(
				request: PasswordRecoveryRequest(email: email),
				onError: { error in
					self.handleError(error)
					self.isLoading = false
				},
				onSuccess: {
					self.state = .confirmation
					self.canResend = false
					self.scheduleResendTimer()
					self.subscribeToDeeplinkedToken()
					self.isLoading = false
				}
			)
		}
	}
}

// MARK: - Confirm email (PasswordRecoveryStage.confirmation)

extension PasswordRecoveryViewModel {
	private func scheduleResendTimer() {
		let timer = Timer.publish(every: resendCodeTimeout, tolerance: nil, on: .main, in: .common, options: nil).autoconnect()
		timerCancellable = timer.sink(receiveValue: { [weak self] _ in
			self?.canResend = true
			self?.timerCancellable = nil
		})
	}

	private func subscribeToDeeplinkedToken() {
		tokenCancellable = AppDelegate.deeplinkTokenPublisher
			.sink { [weak self] in
				guard let self = self else { return }
				self.receivedToken = $0
				self.state = .passwordChange
				self.timerCancellable = nil
				self.canResend = false
			}
	}
}

// MARK: - Change Password (PasswordRecoveryStage.passwordChange)

extension PasswordRecoveryViewModel {
	var isReadyForPasswordChange: Bool {
		[passwordValidation, confirmationPasswordValidation].allSatisfy {
			$0 == .valid
		}
	}

	func validatePasswordConfirmation() -> ValidationResult {
		password == passwordConfirmation ? .valid : .invalid("Passwords must match")
	}

	func changePassword() {
		passwordValidation = validatePassword()
		confirmationPasswordValidation = validatePasswordConfirmation()
		guard isReadyForPasswordChange, let token = receivedToken else { return }

		isLoading = true
		userStore.resetPassword(
			request: ResetPasswordRequest(newPassword: password, token: token),
			onError: { error in
				self.handleError(error)
				self.isLoading = false
			},
			onSuccess: {
				self.popView = true
				self.isLoading = false
			}
		)
	}
}

// MARK: - Validations

extension PasswordRecoveryViewModel: EmailFieldValidator {}
extension PasswordRecoveryViewModel: PasswordFieldValidator {}
extension PasswordRecoveryViewModel: PropertyValidating {}
