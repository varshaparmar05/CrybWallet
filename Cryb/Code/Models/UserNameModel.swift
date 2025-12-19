//
//  UserNameModel.swift
//  Cryb
//
//  Created by Yagnik Suthar on 11/02/22.
//

import Foundation

struct UserNameModel {
	let isAvailable: Bool?
	let errorMsg: [String]?

	init(isAvailable: Bool? = false, errorMsg: [String]? = []) {
		self.isAvailable = isAvailable
		self.errorMsg = errorMsg
	}
}
