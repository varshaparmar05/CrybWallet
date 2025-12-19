//
//  APIClient.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Combine
import Foundation
import Networking

final class APIClient {
	let crybRestAPI: CrybRestApi
	let appConfiguration: AppConfiguration

	init(appConfiguration: AppConfiguration, userDefaults: UserDefaultManager) {
		self.appConfiguration = appConfiguration

		crybRestAPI = CrybRestApi(
			apiUrl: appConfiguration.crybBackendConfiguration.apiBaseURL.absoluteString,
			apiKey: appConfiguration.crybAuthToken ?? "",
			userDefaults: userDefaults
		)
	}
}
