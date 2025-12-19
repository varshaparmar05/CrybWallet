//
//  Tracker.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 31/03/2022.
//

import Firebase
import Foundation

final class Tracker {
	static let shared = Tracker()

	func start(user: User) {
		Analytics.setDefaultEventParameters(["user_id": user.id])
	}

	func log(_ event: String, params: [String: Any] = [:]) {
		Analytics.logEvent(event, parameters: params)
		Logger.success("Logged \(event)")
	}
}

extension Tracker {
	func logJoinedCommunity(community: Community) {
		logCommunityEvent("join_community", community: community)
	}

	func logOpenCommunity(community: Community) {
		logCommunityEvent("community_open", community: community)
	}

	func logCommunityEvent(_ event: String, community: Community, params: [String: Any] = [:]) {
		var updatedParams = params
		updatedParams["community_id"] = community.id
		if let name = community.coin.name {
			updatedParams["community_name"] = name
		}
		log(event, params: updatedParams)
	}

	func logChannelOpen(community: Community, channel: Channel) {
		logChatEvent("chat_channel_open", community: community, channel: channel)
	}

	func logSendMessage(community: Community, channel: Channel) {
		logChatEvent("chat_message_sent", community: community, channel: channel, params: ["date_time": Date().asReadableString])
	}

	func logInfoEvent(_ event: String, community: Community, info: Info) {
		let params = ["key_info_pg_id": info.id, "key_info_pg_name": info.title]
		Tracker.shared.logCommunityEvent(event, community: community, params: params)
	}

	func logChatEvent(_ event: String, community: Community, channel: Channel, params: [String: Any] = [:]) {
		var updatedParams = params
		updatedParams["channel_id"] = channel.id
		updatedParams["channel_name"] = channel.name
		logCommunityEvent(event, community: community, params: updatedParams)
	}
}
