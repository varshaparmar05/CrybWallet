//
//  User.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Foundation

struct User: Equatable, Hashable {
	let id: String
	let firstName: String?
	let lastName: String?
	let email: String?
	let authToken: String
	var chatServiceToken: String?
	var fullName: String?
	let avatar: Asset?
	let username: String?
    var selected_currency: String?

	init(id: String = "",
	     firstName: String = "",
	     lastName: String = "",
	     email: String = "",
	     token: String = "",
	     chatServiceToken: String? = nil,
	     avatar: Asset? = nil,
         username: String = "",
         selected_currency: String = "") {
		self.id = id
		self.firstName = firstName
		self.lastName = lastName
		self.email = email
		authToken = token
		self.chatServiceToken = chatServiceToken
		self.avatar = avatar
		self.username = username
        self.selected_currency = selected_currency
	}

	mutating func getFullName() -> String {
		fullName = fullName == nil ? "\(firstName ?? "") \(lastName ?? "")" : fullName
		return fullName ?? ""
	}
}
