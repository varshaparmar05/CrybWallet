//
//  Community.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 22/02/2022.
//

struct Community: Identifiable, Hashable {
	let id: String
	let coin: Coin
	let cardColour: String?
	let membersCount: Int?
	let description: String?
	var guidelines: String?
	let membersAvatar: [Asset]?
}
