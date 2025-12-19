//
//  CommunityMember.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 25/02/2022.
//

import Foundation

// swiftlint:disable identifier_name
struct UserCommunityJson: Decodable {
	let current_member: CommunityMemberJson
	let community: CommunityJson
}

extension UserCommunityJson {
	var asModel: UserCommunity {
		UserCommunity(member: current_member.asModel, community: community.asModel)
	}
}

struct CommunityMemberJson: Decodable {
	let member_id: String
	let roles: [RoleJson]?
	let community_id: String
	let joined_at: String
	let left_at: String?
	let blocked_at: String?
	let is_admin: Bool?
	let user: UserJSON?
}

extension CommunityMemberJson {
	var asModel: CommunityMember {
		CommunityMember(
			id: member_id,
			roles: roles?.compactMap { $0.asModel } ?? [],
			communityId: community_id,
			isAdmin: is_admin ?? false,
			joiningDate: joined_at.toDate(),
			leftDate: left_at?.toDate(),
			blockedDate: blocked_at?.toDate(),
			user: user?.asModel
		)
	}
}

struct RoleJson: Decodable {
	let identifier, display_name: String
	let member_count: Int?
}

extension RoleJson {
	var asModel: Role {
		Role(identifier: identifier, displayName: display_name, memberCount: member_count)
	}
}

// swiftlint:enable identifier_name
