//
//  UserModelJson.swift
//  Cryb
//
//  Created by Yagnik Suthar on 16/02/22.
//

import Foundation

// swiftlint:disable identifier_name
struct UserJSON: Decodable {
	let id: String
	let first_name: String?
	let last_name: String?
	let email: String?
	let auth_token: String?
	let stream_auth_token: String?
	let username: String?
	let avatar: AssetJson?
    let selected_currency: String?
}

// swiftlint:enable identifier_name
extension UserJSON {
	var asModel: User {
		return User(
			id: id,
			firstName: first_name ?? "",
			lastName: last_name ?? "",
			email: email ?? "",
			token: auth_token ?? "",
			chatServiceToken: stream_auth_token,
			avatar: avatar?.asModel,
			username: username ?? "",
            selected_currency: selected_currency ?? ""
		)
	}
}
