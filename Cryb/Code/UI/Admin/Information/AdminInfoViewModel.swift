//
//  AdminInfoViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 29/03/2022.
//

import Foundation

final class AdminInfoViewModel: ObservableObject {
	private var store: CommunityStore
	private var community: Community

	@Published var infoPages: [Info] = []
	@Published var state: State = .loading

	init(community: Community, communityStore: CommunityStore) {
		store = communityStore
		self.community = community
		getInfoPages()
	}

	func getInfoPages() {
		state = .loading
		store.getKeyInfoPages(communityId: community.id, onSuccess: { [weak self] info in
			self?.infoPages = info
			self?.state = .info
		})
	}

	enum State {
		case loading, info
	}
}
