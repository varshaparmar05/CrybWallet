//
//  ChannelsSettingsAddOrEditViewModel.swift
//  Cryb
//
//  Created by Sacha on 23/03/2022.
//

import Foundation
import Combine
import SwiftUI

class ChannelsSettingsAddOrEditViewModel: ObservableObject {

	@Published var roles = [ChannelRole]()
	@Published var roleItems = [ChannelRoleItem]()
	@Published var editedChannelRoles = [ChannelRole]()
	@Published var channelName = ""
	private var cancellables = Set<AnyCancellable>()

	var isSaveButtonEnabled: Bool {
		!channelName.isEmpty && !editedChannelRoles.isEmpty
	}

	private let repository: ChannelRepository
	let community: Community
	let channel: Channel?

	init(repository: ChannelRepository, community: Community, channel: Channel?) {
		self.repository = repository
		self.community = community
		self.channel = channel
		self.editedChannelRoles = channel?.roles ?? []
		self.channelName = channel?.name ?? ""
	}

	func refresh() {
		repository.fetchChannelRoles(community: community)
			.replaceError(with: [])
			.sink(receiveValue: { [weak self] fetchedRoles in
				withAnimation {
					self?.roles = fetchedRoles
					self?.roleItems = self?.buildRoleItems() ?? []
				}
			})
			.store(in: &cancellables)
	}

	private func buildRoleItems() -> [ChannelRoleItem] {
		return roles.map { role in
			let isSelected = editedChannelRoles.contains(role)
			return ChannelRoleItem(role: role, isSelected: isSelected)
		}
	}

	func roleItemTapped(roleItem: ChannelRoleItem) {
		if roleItem.isSelected {
			if let index = editedChannelRoles.firstIndex(of: roleItem.role) {
				editedChannelRoles.remove(at: index)
			}
		} else {
			editedChannelRoles.append(roleItem.role)
		}
		roleItems = buildRoleItems()
	}

	func editChannel(completion: @escaping () -> Void) {
		guard var channel = channel else {
			return
		}
		channel.name = channelName
		channel.roles = editedChannelRoles
		repository.editChannel(channel: channel, community: community)
			.sink(receiveValue: {
				completion()
			})
			.store(in: &cancellables)
	}

	func addChannel(completion: @escaping () -> Void) {
		repository.addChannel(
			name: channelName,
			roles: editedChannelRoles,
			community: community)
			.onSuccessComplete { [weak self] channel in
				self?.logCreateChannel(channel: channel)
				completion()
			}
			.store(in: &cancellables)
	}

	private func logCreateChannel(channel: Channel) {
		Tracker.shared.logChatEvent("channel_created", community: community, channel: channel)
	}
}
