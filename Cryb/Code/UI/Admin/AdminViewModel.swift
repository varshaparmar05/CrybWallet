//
//  CommunityManagementViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 04/03/2022.
//

import Foundation

final class AdminViewModel: ObservableObject {
	@Published var community: Community
	@Published var isLoading: Bool = true
	@Published var keyInfos: [Info] = CommunityPreviewData.infoList

	private let communityStore: CommunityStore

	init(community: Community, communityStore: CommunityStore) {
		self.community = community
		self.communityStore = communityStore

		getCommunityDetails(id: community.id)
	}

	func getCommunityDetails(id: String) {
		communityStore.getCommunity(id: id, onError: { [weak self] _ in
			self?.isLoading = false
		}, onSuccess: { [weak self] community in
			self?.isLoading = false
			self?.community = community
		})
	}
}
