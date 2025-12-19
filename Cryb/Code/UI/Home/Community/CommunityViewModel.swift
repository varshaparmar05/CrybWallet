//
//  CommunityViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 18/02/2022.
//

import Combine
import Foundation

class CommunityViewModel: ObservableObject {
	@Published var currentCommunity: UserCommunity?

	@Published var userCommunities: [UserCommunity] = []
	@Published var isAdmin: Bool = false
	@Published var showAdminSettings: Bool = false
	@Published var showCommunitiesMenu: Bool = false
	@Published var showInfoPage: Bool = false
	@Published var communityState: CommunityState = .empty

	@Published var isShowingChatDetailView = false

	@Published var selectedChannel: Channel?

	let channelRepository: ChannelRepository

	var communityStore: CommunityStore

	init(communityStore: CommunityStore, channelRepository: ChannelRepository) {
		self.communityStore = communityStore
		self.channelRepository = channelRepository
		initialize()
	}

	func initialize() {
		communityStore.$userCommunities
			.assign(to: &$userCommunities)

		communityStore.$selectedCommunity
			.assign(to: &$currentCommunity)

		if userCommunities.isEmpty {
			communityState = .empty
			refreshUserCommunities()
		} else {
			communityState = .communities
		}
	}

	func refreshUserCommunities() {
		communityState = .loading
		communityStore.refreshUserCommunities(
			onError: { [weak self] _ in
				self?.communityState = .error
			},
			onSuccess: { [weak self] communities in
				if communities.isEmpty {
					self?.communityState = .empty
				} else {
					self?.getCommunityDetails()
				}
			}
		)
	}

	func getCommunityDetails() {
		if let id = currentCommunity?.community.id {
			getCommunityDetails(id: id)
		} else {
			communityState = .empty
		}
	}

	private func getCommunityDetails(id: String) {
		communityState = .loading
		communityStore.getCommunity(
			id: id,
			onError: { [weak self] _ in
				self?.communityState = .error
			},
			onSuccess: { [weak self] _ in
				self?.communityState = .communities
			}
		)
	}

	func changeCurrentCommunity(community: UserCommunity) {
		communityStore.updateSelectedCommunity(community: community)
	}

	func leaveCommunity(userCommunity: UserCommunity) {
		communityStore.leaveCommunity(userCommunity.community)
	}

	enum CommunityState {
		case loading, communities, empty, error,privatechat
	}
}
