//
//  CrybRestApi+Auth.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Combine
import Foundation
import Networking
import UIKit

extension CrybRestApi: AuthentificationRepository {
	func logIn(request: SignInRequest) -> AnyPublisher<User, SignInError> {
		post(
			"/auth/login",
			params: request.params ?? [:]
		).map { (curentUserJSON: UserJSON) in
			let user = curentUserJSON.asModel
			self.authenticationToken = user.authToken
			return user
		}
		.mapError { $0.toSignInError() }
		.eraseToAnyPublisher()
	}

	func register(request: SignUpRequest) -> AnyPublisher<User, SignUpError> {
		post(
			"/auth/register",
			params: request.params ?? [:]
		).map { (curentUserJSON: UserJSON) in
			let user = curentUserJSON.asModel
			self.authenticationToken = user.authToken
			return user
		}
		.mapError {
			$0.toSignUpError()
		}
		.eraseToAnyPublisher()
	}

	func checkUserName(request: UsernameRequest) -> AnyPublisher<UserNameModel, UserNameError> {
		post(
			"/auth/check-username",
			params: request.params ?? [:]
		).map { (userNameModelJSON: UserNameModelJSON) in
			userNameModelJSON.toModel()
		}
		.mapError {
			$0.toUserNameError()
		}
		.eraseToAnyPublisher()
	}

	func uploadProfilePicture(request: ProfilePicRequest) -> AnyPublisher<Asset, Error> {
		if let data = request.image.asData {
			let multipartImage = MultipartData(name: "image", fileData: data, fileName: "profile_image.jpg", mimeType: "image/jpeg")
			return post("/profile-picture", multipartData: multipartImage)
				.compactMap { (asset: AssetJson?, _) in asset?.asModel }
				.eraseToAnyPublisher()
		} else {
			return Fail(error: EncodingError.encodingFailed).eraseToAnyPublisher()
		}
	}

	func updateUserProfile(request: UpdateUserProfileRequest) -> AnyPublisher<User, UserNameError> {
		patch(
			"/me",
			params: request.params ?? [:]
		).map { (curentUserJSON: UserJSON) in
			curentUserJSON.asModel
		}
		.mapError {
			$0.toUserNameError()
		}
		.eraseToAnyPublisher()
	}

	func getUserProfile() -> AnyPublisher<User, Error> {
		get(
			"/me"
		).map { (curentUserJSON: UserJSON) in
			curentUserJSON.asModel
		}
		.eraseToAnyPublisher()
	}

	func requestPasswordReset(request: PasswordRecoveryRequest) -> AnyPublisher<Void, PasswordRecoveryError> {
		post(
			"/auth/password-reset",
			params: request.params ?? [:]
		).map {
			// FIXME: - -- Need response when Deeplinking is added
			$0
		}
		.mapError {
			$0.toPasswordRecoveryError()
		}
		.eraseToAnyPublisher()
	}
    
    func requestSaveCurrency(request: SaveCurrencyRequest) -> AnyPublisher<Void, SaveCurrencyError> {
        post(
            "/set-currency",
            params: request.params ?? [:]
        )
        .mapError {
            $0.toSaveCurrencyError()
        }
        .eraseToAnyPublisher()
    }
    func saveContactUs(request: ContactUsRequest) -> AnyPublisher<Void, ContactUSError> {
        post(
            "/contact-us",
            params: request.params ?? [:]
        )
        .mapError {
            $0.contactUSError()
            
        }
        .eraseToAnyPublisher()
    }

	func changePassword(request: ChangePasswordRequest) -> AnyPublisher<Void, ChangePasswordError> {
		post(
			"/auth/password-change",
			params: request.params ?? [:]
		)
		.mapError {
			$0.toChangePasswordError()
		}
		.eraseToAnyPublisher()
	}

	func resetPassword(request: ResetPasswordRequest) -> AnyPublisher<Void, PasswordRecoveryError> {
		post(
			"/auth/password-reset-confirm",
			params: request.params ?? [:]
		)
		.mapError {
			$0.toPasswordRecoveryError()
		}
		.eraseToAnyPublisher()
	}
}

extension UserJSON: NetworkingJSONDecodable {}
extension UserNameModelJSON: NetworkingJSONDecodable {}
extension AssetJson: NetworkingJSONDecodable {}
