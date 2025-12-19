//
//  UserStore.swift
//  Cryb
//
//  Created by Yagnik Suthar on 09/02/22.
//

import Combine
import UIKit

final class UserStore: ObservableObject {
	private let api: AuthentificationRepository
	private var cancellables = Set<AnyCancellable>()
	private let userDefaultManager: UserDefaultManager

	@Published var user: User?

	@Published var isUserLoggedIn: Bool = false {
		didSet {
			userDefaultManager.isUserLogin = isUserLoggedIn
		}
	}

	init(api: AuthentificationRepository, userDefaultManager: UserDefaultManager) {
		self.api = api
		self.userDefaultManager = userDefaultManager
		isUserLoggedIn = userDefaultManager.isUserLogin
	}

	func login(request: SignInRequest, onError: @escaping (SignInError) -> Void, onSuccess: @escaping (User) -> Void) {
		api.logIn(request: request)
			.onError { error in
				onError(error)
			}
			.onSuccessComplete { [weak self] user in
				self?.user = user
				self?.userDefaultManager.accessToken = user.authToken
				self?.userDefaultManager.chatServiceToken = user.chatServiceToken
				self?.isUserLoggedIn = true
				ChatService.shared.connect(user: user)
				Tracker.shared.start(user: user)
				Tracker.shared.log("sign_in")
				onSuccess(user)
			}
			.store(in: &cancellables)
	}

	func register(request: SignUpRequest, onError: @escaping (SignUpError) -> Void, onSuccess: @escaping (User) -> Void) {
		api.register(request: request)
			.onError { error in
				onError(error)
			}
			.onSuccessComplete { [weak self] user in
				self?.user = user
				self?.userDefaultManager.accessToken = user.authToken
				self?.userDefaultManager.chatServiceToken = user.chatServiceToken
				ChatService.shared.connect(user: user)
				self?.isUserLoggedIn = false
				Tracker.shared.start(user: user)
				Tracker.shared.log("sign_up")
				onSuccess(user)
			}
			.store(in: &cancellables)
	}

	func logout() {
        ChatService.shared.unRegsisterDevice()
        ChatService.shared.disconectUser()
		userDefaultManager.clearAllData()
		user = nil
		isUserLoggedIn = false
        userDefaultManager.isUserLogin = false
        UserDefaultManager.shared.userID = ""
        
	}

	func checkUserName(request: UsernameRequest, onError: ((UserNameError) -> Void)? = nil, onSuccess: ((UserNameModel) -> Void)? = nil) {
		api.checkUserName(request: request)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { userNameModel in
				onSuccess?(userNameModel)
			}
			.store(in: &cancellables)
	}

	func uploadProfilePic(image: UIImage, onError: ((Error) -> Void)? = nil, onSuccess: ((String) -> Void)? = nil) {
		api.uploadProfilePicture(request: ProfilePicRequest(image: image))
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { asset in
				onSuccess?(asset.id)
			}
			.store(in: &cancellables)
	}

	func updateUserProfile(firstname: String? = nil,
	                       username: String? = nil,
	                       avatarId: String? = nil,
	                       onError: ((UserNameError) -> Void)? = nil,
	                       onSuccess: ((User) -> Void)? = nil) {
		let request = UpdateUserProfileRequest(firstName: firstname ?? user?.firstName, username: username ?? user?.username, avatar: avatarId ?? user?.avatar?.id)
		api.updateUserProfile(request: request)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { [weak self] user in
				self?.user = user
                ChatService.shared.connect(user: user)
				onSuccess?(user)
			}
			.store(in: &cancellables)
	}

	func getUserProfile(onError: ((Error) -> Void)? = nil, onSuccess: (() -> Void)? = nil) {
		api.getUserProfile()
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { [weak self] user in
				self?.user = user
				self?.user?.chatServiceToken = self?.userDefaultManager.chatServiceToken
				Tracker.shared.start(user: user)
				onSuccess?()
			}
			.store(in: &cancellables)
	}

	func requestPasswordReset(request: PasswordRecoveryRequest, onError: ((PasswordRecoveryError) -> Void)? = nil, onSuccess: (() -> Void)? = nil) {
		api.requestPasswordReset(request: request)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { _ in
				onSuccess?()
			}
			.store(in: &cancellables)
	}

    func requestSaveCurrency(request: SaveCurrencyRequest, onError: ((SaveCurrencyError) -> Void)? = nil, onSuccess: (() -> Void)? = nil) {
        api.requestSaveCurrency(request: request)
            .onError { error in
                onError?(error)
            }
            .onSuccessComplete { _ in
                onSuccess?()
            }
            .store(in: &cancellables)
    }
    
    func requestSubmitContactUs(request: ContactUsRequest, onError: ((ContactUSError) -> Void)? = nil, onSuccess: (() -> Void)? = nil) {
        api.saveContactUs(request: request)
            .onError { error in
                onError?(error)
            }
            .onSuccessComplete { _ in
                onSuccess?()
            }
            .store(in: &cancellables)
    }
    
	func changePassword(request: ChangePasswordRequest,
	                    onError: ((ChangePasswordError) -> Void)? = nil,
	                    onSuccess: (() -> Void)? = nil) {
		api.changePassword(request: request)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { _ in
				onSuccess?()
			}
			.store(in: &cancellables)
	}

	func resetPassword(request: ResetPasswordRequest,
	                   onError: ((PasswordRecoveryError) -> Void)? = nil,
	                   onSuccess: (() -> Void)? = nil) {
		api.resetPassword(request: request)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { _ in
				onSuccess?()
			}
			.store(in: &cancellables)
	}
}
