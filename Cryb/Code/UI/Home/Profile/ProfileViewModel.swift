//
//  ProfileViewModel.swift
//  Cryb
//
//  Created by Yagnik Suthar on 17/02/22.
//

import Combine
import Foundation
import SwiftUI

final class ProfileViewModel: ObservableObject {
	let userStore: UserStore
	private let communityStore: CommunityStore

	@Published var isLoading: Bool = false
	@Published var isErrorPresented: Bool = false
	@Published var isProfilePicRemoved = false

	@Published var commonError: CommonNetworkError? {
		didSet {
			isErrorPresented = commonError != nil
		}
	}

	@Published var selectedPage: CMSPages = .termsAndCondition

	@Published var user: User?
	@Published var isPhotoChanged = false

	var newPhoto: UIImage?

	init(userStore: UserStore, communityStore: CommunityStore) {
		self.userStore = userStore
		self.communityStore = communityStore

		userStore.$user
			.assign(to: &$user)
	}

	func getUser() -> User {
		return userStore.user ?? User()
	}

	func logoutUser() {
		userStore.logout()
		communityStore.reset()
	}

	func fetchProfile() {
		isLoading = true
		userStore.getUserProfile(
			onError: { [weak self] error in
				self?.commonError = CommonNetworkError(error.localizedDescription)
				self?.isLoading = false
			}, onSuccess: { [weak self] in
				self?.isLoading = false
			}
		)
	}

	func uploadPhoto() {
		if let photo = newPhoto {
			isLoading = true
			userStore.uploadProfilePic(
				image: photo,
				onError: { [weak self] error in
					self?.commonError = CommonNetworkError(error.localizedDescription)
					self?.isLoading = false
				},
				onSuccess: { [weak self] avatarId in
					self?.updateUserProfile(avatarId: avatarId)
				}
			)
		} else {
			Logger.error("Couldn't upload avatar")
		}
	}

	func updateUserProfile(avatarId: String?) {
		isLoading = true
		userStore.updateUserProfile(
			avatarId: isProfilePicRemoved ? "" : avatarId,
			onError: { [weak self] error in
				self?.isLoading = false
			},
			onSuccess: { [weak self] user in
				self?.newPhoto = self?.newPhoto
				self?.isPhotoChanged = false
				self?.isLoading = false
			}
		)
	}

	func save() {
		if newPhoto != nil {
			uploadPhoto()
		} else {
			updateUserProfile(avatarId: nil)
		}
	}
}
