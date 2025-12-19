//
//  SignUpUsernameViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 21/03/2022.
//

import Combine
import Foundation
import SwiftUI

final class SignUpUsernameViewModel: ObservableObject {
	@Published var userName: String = "" {
		didSet {
			optionalAwareValidation(
				validator: validateUserName,
				currentValidation: \.userNameValidation
			)
		}
	}

	@Published var userNameValidation: ValidationResult?
	@Published var isLoading: Bool = false
	@Published var isErrorPresented: Bool = false
	@Published var isUserNameErrorPresented: Bool = false
	@Published var error: SignUpError? {
		didSet {
			isErrorPresented = error != nil
		}
	}

	@Published var errorUserName: UserNameError? {
		didSet {
			isUserNameErrorPresented = errorUserName != nil
		}
	}

	@Published var newPhoto: UIImage?
	@Published var avatarId: String?
	private var subscriptions = Set<AnyCancellable>()
	@Published var isUsenameAdded: Bool = false

	private var userStore: UserStore
	private var signUpCancellable: AnyCancellable?

	init(userStore: UserStore) {
		self.userStore = userStore
		checkUserNameOnTextChanged()
	}

	func checkUserNameOnTextChanged() {
		$userName
			.debounce(for: .seconds(1), scheduler: DispatchQueue.main)
			.sink(receiveValue: { [weak self] textValue in
				if !textValue.isEmpty {
					self?.submitForCheckUserName()
				}
			})
			.store(in: &subscriptions)
	}

	func submitForCheckUserName() {
		userNameValidation = validateUserName()
		if isFormValidForUserName {
			userStore.checkUserName(
				request: UsernameRequest(username: userName.replacingOccurrences(of: "@", with: "")),
				onError: { [weak self] error in
					self?.handleError(error)
				},
				onSuccess: { [weak self] userNameValidationResult in
					if let isAvailable = userNameValidationResult.isAvailable, !isAvailable, let errorMessage = userNameValidationResult.errorMsg {
						self?.userNameValidation = .invalid(errorMessage.first ?? "")
					} else {
						// FIXME: - -- put text if valid temp commented
						// self.userNameValidation = .valid("Available")
					}
				}
			)
		}
	}

	func uploadPhoto() {
		if let photo = newPhoto {
			isLoading = true
			userStore.uploadProfilePic(
				image: photo,
				onError: { [weak self] _ in
					self?.isLoading = false
				},
				onSuccess: { [weak self] avatarId in
					self?.avatarId = avatarId
					self?.updateUser()
				}
			)
		} else {
			Logger.error("Couldn't upload avatar")
		}
	}

	func updateUser() {
		isLoading = true
		userStore.updateUserProfile(
			username: userName.replacingOccurrences(of: "@", with: ""),
			avatarId: avatarId,
			onError: { [weak self] error in
				self?.handleError(error)
				self?.isLoading = false
			},
			onSuccess: { [weak self] user in
				self?.isLoading = false
				self?.userStore.isUserLoggedIn = true
			}
		)
	}

	func save() {
		if newPhoto != nil {
			uploadPhoto()
		} else {
			updateUser()
		}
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

	func imageUpdated() {
		// FIXME: - -- Check if there is need for specific size error
	}
}

// MARK: - Validations

extension SignUpUsernameViewModel {
	func validateUserName() -> ValidationResult {
		validateNotEmpty(userName)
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
}

extension SignUpUsernameViewModel: PropertyValidating {}
