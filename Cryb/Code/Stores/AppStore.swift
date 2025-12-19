//
//  AppStore.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 22/03/2022.
//

import Foundation

final class AppStore: ObservableObject {
	let appConfiguration: AppConfiguration

	private(set) lazy var userDefaultManager: UserDefaultManager = .init()

	private(set) lazy var apiClient: APIClient = .init(appConfiguration: appConfiguration, userDefaults: userDefaultManager)

	private(set) lazy var authRepository: AuthentificationRepository = apiClient.crybRestAPI
	private(set) lazy var userStore: UserStore = .init(api: authRepository, userDefaultManager: userDefaultManager)

	private(set) lazy var communityRepository: CommunityRepository = apiClient.crybRestAPI
	private(set) lazy var communityStore: CommunityStore = .init(communityRepository: communityRepository)

	private(set) lazy var channelRepository: ChannelRepository = apiClient.crybRestAPI

	init(appConfiguration: AppConfiguration) {
		self.appConfiguration = appConfiguration
	}
}
