//
//  CrybRestApi.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Combine
import Foundation
import Networking

final class CrybRestApi: NetworkingService {
	private let kAuthorizationKey = "Authorization"

	var network: NetworkingClient
	let baseUrl: String
	var authenticationToken: String? {
		didSet {
			setAuthToken()
		}
	}

	var cancellables = Set<AnyCancellable>()

	init(apiUrl: String, apiKey: String, userDefaults: UserDefaultManager) {
		baseUrl = apiUrl
		let client = NetworkingClient(baseURL: apiUrl)
		client.logLevels = .debug
		client.headers["Accept"] = "application/json"
		client.headers["X-api-key"] = apiKey
		client.parameterEncoding = .json

		authenticationToken = userDefaults.accessToken

		network = client
		setAuthToken()
	}

	func setAuthToken() {
		if let token = authenticationToken, !token.isEmpty {
			network.headers[kAuthorizationKey] = "Token \(token)"
		} else {
			network.headers[kAuthorizationKey] = nil
		}
	}
}

extension CrybRestApi {
	func post<T: NetworkingJSONDecodable>(
		_ route: String,
		params: Params = Params(),
		multipartData: MultipartData
	) -> AnyPublisher<(T?, Progress), Error> {
		unwrapResponse(network.post(route, params: params, multipartData: multipartData))
	}

	func post<T: NetworkingJSONDecodable>(
		_ route: String,
		params: Params = Params(),
		multipartData: [MultipartData]
	) -> AnyPublisher<(T?, Progress), Error> {
		unwrapResponse(network.post(route, params: params, multipartData: multipartData))
	}

	private func unwrapResponse<T: NetworkingJSONDecodable>(_ from: AnyPublisher<(Data?, Progress), Error>) -> AnyPublisher<(T?, Progress), Error> {
		from.tryMap { data, progress in
			var response: T?
			if let data = data, let json = try? JSONSerialization.jsonObject(with: data, options: []) {
				response = try? NetworkingParser().toModel(json, keypath: nil)
			}
			return (response, progress)
		}
		.eraseToAnyPublisher()
	}
}

extension PageJson: NetworkingJSONDecodable {}
