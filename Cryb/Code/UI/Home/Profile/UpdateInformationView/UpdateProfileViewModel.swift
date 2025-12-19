//
//  UpdateProfileViewModel.swift
//  Cryb
//
//  Created by Yagnik Suthar on 21/02/22.
//

import Combine
import Foundation
import SwiftUI

final class UpdateProfileViewModel: ObservableObject {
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

	@Published var oldPassword: String = "" {
		didSet {
			optionalAwareValidation(
				validator: validateOldPassword,
				currentValidation: \.oldPasswordValidation
			)
		}
	}

	@Published var newPassword: String = "" {
		didSet {
			optionalAwareValidation(
				validator: validateNewPassword,
				currentValidation: \.newPasswordValidation
			)
		}
	}

	@Published var passwordConfirmation: String = "" {
		didSet {
			optionalAwareValidation(
				validator: validateNewConfirmPassword,
				currentValidation: \.confirmationPasswordValidation
			)
		}
	}

	@Published var userName: String = "" {
		didSet {
			optionalAwareValidation(
				validator: validateUserName,
				currentValidation: \.userNameValidation
			)
			if userName == userStore.user?.username {
				showsValidation = false
			} else {
				showsValidation = true
			}
		}
	}

	@Published var firstNameValidation: ValidationResult?
	@Published var emailValidation: ValidationResult?
	@Published var oldPasswordValidation: ValidationResult?
	@Published var newPasswordValidation: ValidationResult?
	@Published var userNameValidation: ValidationResult?
	@Published var confirmationPasswordValidation: ValidationResult?
	@Published var isLoading: Bool = false
	@Published var isErrorPresented: Bool = false
	@Published var isUserNameErrorPresented: Bool = false
	@Published var isPasswordErrorPresented: Bool = false
	@Published var showsValidation = false
	@Published var showUserNameIndicator: Bool = false
	@Published var popView: Bool = false
	@Published var errorUserName: UserNameError? {
		didSet {
			isUserNameErrorPresented = errorUserName != nil
		}
	}

	@Published var errorPassword: PasswordRecoveryError? {
		didSet {
			isPasswordErrorPresented = errorPassword != nil
		}
	}

	@Published var errorChangePassword: ChangePasswordError? {
		didSet {
			isErrorPresented = errorChangePassword != nil
		}
	}

	private var cancellables = Set<AnyCancellable>()
	@Published var isUsenameAdded: Bool = false
	@Published var selectedPage: CMSPages = .termsAndCondition

	@Published var stage: ProfileUpdateState = .displayName
	private var userStore: UserStore
	private var signUpCancellable: AnyCancellable?
	@Published var user: User?

	init(userStore: UserStore) {
		self.userStore = userStore
		checkUserNameOnTextChanged()

		userStore.$user
			.onSuccessComplete { [weak self] user in
				self?.user = user
				if let user = user {
					self?.fillWith(fetchedUser: user)
				}
			}
			.store(in: &cancellables)
	}

	func fillWith(fetchedUser: User) {
		user = fetchedUser
		firstName = fetchedUser.firstName ?? ""
		email = fetchedUser.email ?? ""
		userName = fetchedUser.username ?? ""
	}

	func checkUserNameOnTextChanged() {
		$userName
			.debounce(for: .seconds(1), scheduler: DispatchQueue.main)
			.sink(receiveValue: { [weak self] textValue in
				guard let self = self else { return }
				if !textValue.isEmpty, self.showsValidation {
					self.submitForCheckUserName()
				}
			})
			.store(in: &cancellables)
	}

	func submitForResetPassword() {
		oldPasswordValidation = validatePassword(text: oldPassword)
		oldPasswordValidation = validateOldPasswordConfirmation()
		newPasswordValidation = validatePassword(text: newPassword)
		confirmationPasswordValidation = validatePasswordConfirmation()

		if isReadyForPasswordChange {
			isLoading = true
			userStore.changePassword(
				request: ChangePasswordRequest(newPassword: newPassword, currentPassword: oldPassword),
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

	func submitForCheckUserName() {
		userNameValidation = validateUserName()
		if isFormValidForUserName {
			isLoading = true
			userStore.checkUserName(
				request: UsernameRequest(username: userName),
				onError: { error in
					self.handleError(error)
					self.isLoading = false
				},
				onSuccess: { userNameValidationResult in
					if let isAvailable = userNameValidationResult.isAvailable,
					   !isAvailable, let errorMessage = userNameValidationResult.errorMsg {
						self.userNameValidation = .invalid(errorMessage.first ?? "")
					}
					self.isLoading = false
				}
			)
		}
	}

	func submitForUpdateUserProfile() {
		isLoading = true
		userStore.updateUserProfile(
			firstname: firstName.isEmpty ? nil : firstName,
			username: userName.isEmpty ? nil : userName,
			onError: { error in
				self.handleError(error)
				self.isLoading = false
			}, onSuccess: { user in
				self.user = user
				self.popView = true
				self.isLoading = false
			}
		)
	}

	private func handleError(_ error: UserNameError) {
		switch error {
		case .networkError:
			errorUserName = error
		case let .validation(validation):
			if let userNameError = validation.userNameValidation {
				userNameValidation = .invalid(userNameError)
			}
		}
	}

	private func handleError(_ error: PasswordRecoveryError) {
		switch error {
		case .networkError:
			errorPassword = error
		case let .validation(validation):
			if let passwordIssue = validation.passwordValidation {
				newPasswordValidation = .invalid(passwordIssue)
			}
		}
	}

	private func handleError(_ error: ChangePasswordError) {
		switch error {
		case .networkError:
			errorChangePassword = error
		case let .validation(validation):
			if let currentPassword = validation.currentPassword {
				oldPasswordValidation = .invalid(currentPassword)
			}
			if let newPassword = validation.newPassword {
				newPasswordValidation = .invalid(newPassword)
			}
		}
	}
}

// MARK: - Validations

extension UpdateProfileViewModel: EmailFieldValidator {}
extension UpdateProfileViewModel: PropertyValidating {}

extension UpdateProfileViewModel {
	func validateFirstName() -> ValidationResult {
		validateNotEmpty(firstName)
	}

	func validateUserName() -> ValidationResult {
		validateNotEmpty(userName)
	}

	func validateOldPassword() -> ValidationResult {
		validateNotEmpty(oldPassword)
	}

	func validateNewPassword() -> ValidationResult {
		validateNotEmpty(newPassword)
	}

	func validateNewConfirmPassword() -> ValidationResult {
		validateNotEmpty(passwordConfirmation)
	}

	private func validateNotEmpty(_ value: String) -> ValidationResult {
		if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
			return .invalid("Must be not empty")
		}
		return .valid
	}

	var isFormValidForUserName: Bool {
		[userNameValidation].allSatisfy {
			$0 == .valid
		}
	}

	var isReadyForPasswordChange: Bool {
		[oldPasswordValidation, newPasswordValidation, confirmationPasswordValidation].allSatisfy {
			$0 == .valid
		}
	}

	func validatePasswordConfirmation() -> ValidationResult {
		newPassword == passwordConfirmation ? .valid : .invalid("Passwords must match")
	}

	func validateOldPasswordConfirmation() -> ValidationResult {
		oldPassword != newPassword ? .valid : .invalid("Passwords must be different")
	}

	func validatePassword(text: String) -> ValidationResult {
		if text.count < 6 {
			return .invalid("Must be 6+ Characters long")
		} else {
			return .valid
		}
	}
}
