//
//  InfoJson.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 28/03/2022.
//

import Foundation

struct InfoJson: Decodable {
	let id: String
	let title: String?
	let body: String?
	let created_at: String?
	let last_updated_at: String?
	let color: String?
	let created_by: InfoCreatorJson?
}

extension InfoJson {
	var asModel: Info {
		Info(id: id, title: title ?? "", body: body, creationDate: created_at?.toDate(), lastUpdate: last_updated_at?.toDate(), color: color ?? "#00A7FF", isNew: false, creator: created_by?.asModel)
	}
}

struct InfoCreatorJson: Decodable {
	let id: String
	let first_name: String?
	let last_name: String?
	let email: String?
	let username: String?
	let avatar: AssetJson?
}

extension InfoCreatorJson {
	var asModel: InfoCreator {
		InfoCreator(id: id, firstName: first_name, lastName: last_name, email: email, username: username, avatar: avatar?.asModel)
	}
}
