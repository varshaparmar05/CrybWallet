//
//  NetworkError+Cryb.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Foundation
import Networking

extension NetworkingError {
	func toErrorsSet() -> JSONErrorsSet? {
		guard
			let jsonError = jsonPayload as? [String: Any],
			let errorJSON = try? JSONSerialization.data(withJSONObject: jsonError, options: JSONSerialization.WritingOptions.prettyPrinted),
			let errorsSet = try? JSONDecoder().decode(JSONErrorsSet.self, from: errorJSON)
		else {
			return nil
		}
		return errorsSet
	}
}

struct JSONErrorsSet: Decodable {
	let errorType: String
	let errors: [JSONErrorEntry]

	enum CodingKeys: String, CodingKey {
		case errorType = "error_type"
		case errors
	}
}

struct JSONErrorEntry: Decodable {
	let field: String?
	let message: String
}

struct CommonNetworkError: LocalizedError {
	let description: String

	init(_ description: String) {
		self.description = description
	}

	var errorDescription: String? {
		description
	}
}

enum Result<T> {
	case success(T)
	case error(Error)
}
