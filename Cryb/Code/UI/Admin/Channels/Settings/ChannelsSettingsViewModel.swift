//
//  ChannelsSettingsViewModel.swift
//  Cryb
//
//  Created by Sacha on 22/03/2022.
//

import Foundation

class ChannelsSettingsViewModel: ObservableObject {
	@Published var channels = [Channel]()
	@Published var isLoading = true
	private let community: Community
	private let repository: ChannelRepository

	init(community: Community, repository: ChannelRepository) {
		self.community = community
		self.repository = repository
	}

	func refresh() {
		isLoading = true
		repository.fetchChannels(community: community)
			.replaceError(with: [])
			.map { [weak self] channels in
				self?.isLoading = false
				return channels
			}
			.assign(to: &$channels)
	}
}
