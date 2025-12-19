//
//  RootViewModel.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Combine
import SwiftUI

final class RootViewModel: ObservableObject {
	@Published var displaySettings = false

	private(set) var appStore: AppStore
	var appConfiguration: AppConfiguration { appStore.appConfiguration }
	@Published var viewState: ContentViewState = .loading

	lazy var communityStore: CommunityStore = appStore.communityStore
	lazy var userStore: UserStore = appStore.userStore
	lazy var channelRepo: ChannelRepository = appStore.channelRepository

	private var cancellables = Set<AnyCancellable>()

	@Published var passwordResetToken: String?

	init(appStore: AppStore) {
		self.appStore = appStore
		initialize()
	}

	func initialize() {
		if userStore.isUserLoggedIn {
			userStore.getUserProfile(onError: { _ in
				self.viewState = .loggedOut
				self.userStore.logout()
				self.checkLoginStatus()
			}, onSuccess: { [weak self] in
				self?.viewState = .loggedIn
				self?.checkLoginStatus()
				if let user = self?.userStore.user {
					ChatService.shared.connect(user: user)
				}
			})
		} else {
			checkLoginStatus()
		}
	}

	func logout() {
		userStore.logout()
	}

	private func checkLoginStatus() {
		userStore.$isUserLoggedIn
			.sink { [weak self] isLoggedIn in
				self?.viewState = isLoggedIn ? .loggedIn : .loggedOut
			}
			.store(in: &cancellables)
	}
}

enum ContentViewState {
	case loading, loggedIn, loggedOut
}
