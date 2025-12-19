//
//  DiscoverViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 23/02/2022.
//

import Combine
import Foundation

final class DiscoverViewModel: ObservableObject {
	let communityStore: CommunityStore

	@Published var communities: [DisplayCommunity] = [] {
		didSet {
			if !communities.isEmpty {
				showError = false
			}
		}
	}

	@Published var selectedCommunity: Community? {
		didSet {
			if let community = selectedCommunity {
				showCommunityPage = community.id != oldValue?.id
			}
		}
	}

	@Published var showCommunityPage = false
	@Published var showError = false

	private var cancellables = Set<AnyCancellable>()

	var communityPageViewModel: CommunityPageViewModel?

	init(communityStore: CommunityStore) {
		self.communityStore = communityStore

		communityStore.$communities
			.onSuccessComplete { [weak self] communities in
				self?.communities = communities.map { community in
					let isJoined = self?.communityStore.userCommunities.contains(where: {
						$0.community.id == community.id
					}) ?? false
					return DisplayCommunity(community: community, isJoined: isJoined)
				}
			}
			.store(in: &cancellables)

		if communityStore.userCommunities.isEmpty {
			refreshCommunities()
		}
	}

	func refreshCommunities() {
		communityStore.refreshUserCommunities(
			onError: { [weak self] _ in
				self?.showError = true
			},
			onSuccess: { [weak self] _ in
				if let communities = self?.communities, communities.isEmpty {
					self?.getCommunities()
				}
			}
		)
	}

	private func getCommunities() {
		communityStore.refreshCommunities { [weak self] in
			self?.showError = true
		}
	}

	func onTapJoinCommunity(community: Community) {
		Tracker.shared.logJoinedCommunity(community: community)
		selectedCommunity = community
	}
}

struct DisplayCommunity: Hashable {
	let community: Community
	let isJoined: Bool
}
