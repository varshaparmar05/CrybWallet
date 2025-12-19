//
//  AuthRequests.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Foundation
import UIKit

struct SignUpRequest: Encodable {
	let firstName: String
	let email: String
	let password: String

	enum CodingKeys: String, CodingKey {
		case firstName = "first_name"
		case email
		case password
	}
}

struct SignInRequest: Encodable {
	let email: String
	let password: String
}

struct UsernameRequest: Encodable {
	let username: String
}

struct ProfilePicRequest {
	let image: UIImage
}

struct UpdateUserProfileRequest: Encodable {
	let firstName: String?
	let username: String?
	let avatar: String?

	enum CodingKeys: String, CodingKey {
		case firstName = "first_name"
		case avatar
		case username
	}
}

struct ResetPasswordRequest: Encodable {
	let newPassword: String?
	let token: String?

	enum CodingKeys: String, CodingKey {
		case newPassword = "new_password"
		case token
	}
}

struct ChangePasswordRequest: Encodable {
	let newPassword: String?
	let currentPassword: String?

	enum CodingKeys: String, CodingKey {
		case newPassword = "new_password"
		case currentPassword = "current_password"
	}
}

struct PasswordRecoveryRequest: Encodable {
	let email: String
}

struct SaveCurrencyRequest: Encodable {
    let user_id: String
    let selected_currency: String
}

struct ContactUsRequest: Encodable {
    let name: String
    let from_email: String
    let subject: String
    let body: String
}
