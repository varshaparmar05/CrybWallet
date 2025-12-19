//
//  AuthentificationRepository.swift
//  Cryb
//
//  Created by Yagnik Suthar on 09/02/22.
//

import Combine
import Foundation

protocol AuthentificationRepository {
	func logIn(request: SignInRequest) -> AnyPublisher<User, SignInError>
	func register(request: SignUpRequest) -> AnyPublisher<User, SignUpError>
	func checkUserName(request: UsernameRequest) -> AnyPublisher<UserNameModel, UserNameError>
	func uploadProfilePicture(request: ProfilePicRequest) -> AnyPublisher<Asset, Error>
	func updateUserProfile(request: UpdateUserProfileRequest) -> AnyPublisher<User, UserNameError>
	func getUserProfile() -> AnyPublisher<User, Error>
	func requestPasswordReset(request: PasswordRecoveryRequest) -> AnyPublisher<Void, PasswordRecoveryError>
    func requestSaveCurrency(request: SaveCurrencyRequest) -> AnyPublisher<Void, SaveCurrencyError>
	func changePassword(request: ChangePasswordRequest) -> AnyPublisher<Void, ChangePasswordError>
	func resetPassword(request: ResetPasswordRequest) -> AnyPublisher<Void, PasswordRecoveryError>
    func saveContactUs(request: ContactUsRequest) -> AnyPublisher<Void, ContactUSError>
}
