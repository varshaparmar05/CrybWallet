//
//  CommunityPageViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 01/03/2022.
//

import Foundation
import SwiftUI

final class CommunityPageViewModel: ObservableObject {
	private var communityStore: CommunityStore

	@Published var community: Community?
	@Published var state: ViewState = .loading
	@Published var shouldClose: Bool = false
	@Published var isJoining: Bool = false

	init(communityStore: CommunityStore, communityId: String) {
		self.communityStore = communityStore
		communityStore.getCommunity(
			id: communityId,
			onError: { [weak self] error in
				Logger.debug("\(error.localizedDescription)")
				self?.shouldClose = true
			}, onSuccess: { [weak self] community in
				self?.state = .introduction(community)
				self?.community = community
			}
		)
	}

	func joinCommunity(onJoined: @escaping () -> Void) {
		if let community = community {
			isJoining = true
			communityStore.joinCommunity(community, onSuccess: onJoined)
		}
	}

	enum ViewState {
		case loading, introduction(Community), guidelines(Community), join(Community)
	}
}
