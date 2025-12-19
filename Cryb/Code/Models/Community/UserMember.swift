//
//  CommunityMember.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 25/02/2022.
//

import Foundation

struct UserCommunity: Hashable {
	let member: CommunityMember
	var community: Community
}

struct CommunityMember: Identifiable, Hashable {
	let id: String
	let roles: [Role]
	let communityId: String
	let isAdmin: Bool
	let joiningDate, leftDate, blockedDate: Date?
	let user: User?
}

struct Role: Hashable {
	let identifier, displayName: String
	let memberCount: Int?
}
