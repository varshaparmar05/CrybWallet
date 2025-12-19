//
//  CrybRestApi+Channels.swift
//  Cryb
//
//  Created by Sacha DSO on 09/03/2022.
//

import Combine
import Foundation
import SwiftUI
import Networking

extension CrybRestApi: ChannelRepository {
	func fetchChannels(community: Community) -> AnyPublisher<[Channel], Error> {
		return get("/communities/\(community.id)/channels/my-channels")
			.map { (page: PageJson<ChannelsResponseJSON>) -> [Channel] in
				page.results.map { $0.toModel() }
			}.eraseToAnyPublisher()
	}

	func fetchChannelRoles(community: Community) -> AnyPublisher<[ChannelRole], Error> {
		return get("/communities/\(community.id)/roles")
			.map { (jsonPage: PageJson<ChannelRoleJSON>) in
							jsonPage.results.map { $0.toModel() }
			}
		.eraseToAnyPublisher()
	}

	func editChannel(channel: Channel, community: Community) -> AnyPublisher<Void, Error> {
		patch("/communities/\(community.id)/channels/\(channel.id)",
					params: [
						"name": channel.name,
						"roles": channel.roles.map { $0.id }
					])
	}

	func addChannel(name: String, roles: [ChannelRole], community: Community) -> AnyPublisher<Channel, Error> {
		post("/communities/\(community.id)/channels",
				 params: [
					"name": name,
					"roles": roles.map { $0.id }
				 ])
			.map { (json: ChannelsResponseJSON) in json.toModel() }
			.eraseToAnyPublisher()
	}
}

private struct ChannelsResponseJSON: Decodable {
	let id: String
	let name: String
	let is_default: Bool
	let community_id: String
	let stream_cid: String
	let roles: [ChannelRoleJSON]
}

struct ChannelRoleJSON: Decodable {
	let identifier: String
	let display_name: String
}

extension ChannelRoleJSON {
	func toModel() -> ChannelRole {
		return ChannelRole(id: identifier, name: display_name)
	}
}

private extension ChannelsResponseJSON {
	func toModel() -> Channel {
		var c = Channel(
			id: id,
			name: name,
			color: defaultColor(forName: name),
			unreadMesssages: 0,
			image: defaultImage(forName: name),
			isNew: false,
			isDefault: is_default,
			roles: roles.map { $0.toModel() }
		)
		c.chatServiceId = id
		c.isDeveloperChannel = roles.map { $0.identifier }.contains("developer")
		return c
	}

	func defaultImage(forName: String) -> String? {
		switch name {
		case "General":
			return "GeneralChannelIcon"
		case "Announcements":
			return "AnnouncementsChannelIcon"
		case "Random":
			return "RandomChannelIcon"
		default:
			return nil
		}
	}

	func defaultColor(forName: String) -> Color {
		switch name {
		case "General":
			return Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0)
		case "Announcements":
			return Color(red: 221 / 255.0, green: 112 / 255.0, blue: 143 / 255.0)
		case "Random":
			return Color(red: 63 / 255.0, green: 170 / 255.0, blue: 226 / 255.0)
		default:
			return .blue
		}
	}
}

extension ChannelsResponseJSON: NetworkingJSONDecodable {}
