//
//  Info.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 09/03/2022.
//

import Foundation

struct Info: Identifiable {
	let id: String
	let title: String
	let body: String?
	let creationDate: Date?
	let lastUpdate: Date?
	let color: String
	let isNew: Bool
	let creator: InfoCreator?
}

struct InfoCreator: Identifiable {
	let id: String
	let firstName: String?
	let lastName: String?
	let email: String?
	let username: String?
	let avatar: Asset?
}
