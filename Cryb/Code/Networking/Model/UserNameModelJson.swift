//
//  UserNameModelJson.swift
//  Cryb
//
//  Created by Yagnik Suthar on 16/02/22.
//

import Foundation

// swiftlint:disable identifier_name
struct UserNameModelJSON: Decodable {
	let isAvailable: Bool
	let errorMsg: [String]?

	enum CodingKeys: String, CodingKey {
		case isAvailable = "is_available"
		case errorMsg = "error_msg"
	}
}

// swiftlint:enable identifier_name

extension UserNameModelJSON {
	func toModel() -> UserNameModel {
		return UserNameModel(isAvailable: isAvailable, errorMsg: errorMsg)
	}
}
