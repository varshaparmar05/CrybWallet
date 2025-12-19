//
//  ChannelsViewModel.swift
//  Cryb
//
//  Created by Sacha on 23/02/2022.
//

import Combine
import Foundation
import SwiftUI

class ChannelsViewModel: ObservableObject {
	@Published var topChannels: [Channel] = PlaceholderData.channelItems.filter { $0.isDefault }
	@Published var channels: [Channel] = PlaceholderData.channelItems.filter { !$0.isDefault }
	@Published var developerChannels: [Channel] = PlaceholderData.channelItems.filter { !$0.isDefault }
	@Published var noChannels = false
	@Published var loaded = false

	private let repository: ChannelRepository
	private var cancellables = Set<AnyCancellable>()

	init(repository: ChannelRepository) {
		self.repository = repository
	}

	func fetchChannels(for community: Community) {
		repository.fetchChannels(community: community).onSuccess { [weak self] fetchedChannels in
			self?.noChannels = fetchedChannels.isEmpty
			self?.topChannels = fetchedChannels
				.filter { $0.isDefault }
				.sorted(by: { c1, c2 -> Bool in
					if c1.name == "General" {
						return true
					}
					if c1.name == "Announcements" {
						return true
					}
					return c1.name < c2.name
				})

			var channels = fetchedChannels
				.sorted { a, b in !a.isDeveloperChannel }
				.filter { !$0.isDefault }
			channels = channels.enumerated().map { index, channel in
				channel.copyChannel(with: Channel.color(for: index))
			}

			self?.channels = channels.filter { !$0.isDeveloperChannel }
			self?.developerChannels = channels.filter { $0.isDeveloperChannel }
			self?.loaded = true
		}
		.sink()
		.store(in: &cancellables)
	}

	enum PlaceholderData {
		static let channelItems: [Channel] = [
			// Default
			Channel(
				id: "Announcements",
				name: "General",
				color: Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0),
				unreadMesssages: 0,
				image: "GeneralChannelIcon",
				isNew: false,
				isDefault: true,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Announcements",
				color: Color(red: 221 / 255.0, green: 112 / 255.0, blue: 143 / 255.0),
				unreadMesssages: 123454,
				image: "AnnouncementsChannelIcon",
				isNew: false,
				isDefault: true,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Random",
				color: Color(red: 63 / 255.0, green: 170 / 255.0, blue: 226 / 255.0),
				unreadMesssages: 0,
				image: "RandomChannelIcon",
				isNew: false,
				isDefault: true,
				roles: []
			),
			// Regular
			Channel(
				id: "Announcements",
				name: "Events",
				color: Color(red: 0 / 255.0, green: 167 / 255.0, blue: 255 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "FAQ",
				color: Color(red: 112 / 255.0, green: 57 / 255.0, blue: 245 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Giveaways",
				color: Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Live",
				color: Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Lounge",
				color: Color(red: 221 / 255.0, green: 112 / 255.0, blue: 143 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Support",
				color: Color(red: 63 / 255.0, green: 170 / 255.0, blue: 226 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Lounge",
				color: Color(red: 221 / 255.0, green: 112 / 255.0, blue: 143 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Support",
				color: Color(red: 63 / 255.0, green: 170 / 255.0, blue: 226 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Lounge",
				color: Color(red: 221 / 255.0, green: 112 / 255.0, blue: 143 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			),
			Channel(
				id: "Announcements",
				name: "Support",
				color: Color(red: 63 / 255.0, green: 170 / 255.0, blue: 226 / 255.0),
				unreadMesssages: 0,
				image: nil,
				isNew: false,
				isDefault: false,
				roles: []
			)
		]
	}
}

extension Channel {
	static func color(for index: Int) -> Color {
		let test = index % 3
		switch test {
		case 0: return Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0)
		case 1: return Color(red: 221 / 255.0, green: 112 / 255.0, blue: 143 / 255.0)
		case 2: return Color(red: 63 / 255.0, green: 170 / 255.0, blue: 226 / 255.0)
		default: return .blue
		}
	}
}
