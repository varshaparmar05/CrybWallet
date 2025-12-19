//
//  CommunityJson.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 23/02/2022.
//

import Foundation
// swiftlint:disable identifier_name
struct CommunityJson: Decodable {
	let id: String
	let coin: CoinJson
	let card_colour: String?
	let members_count: Int?
	let description, guidelines: String?
	let members_avatar: [AssetJson]?
}

extension CommunityJson {
	var asModel: Community {
		Community(id: id, coin: coin.asModel, cardColour: card_colour, membersCount: members_count, description: description, guidelines: guidelines, membersAvatar: members_avatar?.compactMap { $0.asModel })
	}
}

struct CommunityGuidelinesJson: Decodable {
	let guidelines: String
}

// swiftlint:enable identifier_name
