//
//  InfoViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 29/03/2022.
//

import Combine
import Foundation

final class InfoViewModel: ObservableObject {
	private var cancellables = Set<AnyCancellable>()
	let store: CommunityStore

	@Published var infoPages: [Info] = CommunityPreviewData.infoList
	@Published var state: State = .loading
	@Published var showInfoPage: Bool = false
	@Published var community: Community?

	var selectedInfo: Info?

	init(communityStore: CommunityStore) {
		store = communityStore
		if let community = store.selectedCommunity?.community {
			getInfoPages(community: community)
		}

		store.$selectedCommunity
			.onSuccessComplete { [weak self] community in
				if let community = community?.community {
					self?.community = community
					self?.getInfoPages(community: community)
				}
			}
			.store(in: &cancellables)
	}

	private func getInfoPages(community: Community) {
		state = .loading
		store.getKeyInfoPages(communityId: community.id, onSuccess: { [weak self] info in
			self?.infoPages = info
			self?.state = .info
		})
	}

	func getInfoDetails(info: Info) {
		if let community = community {
			store.getKeyInfoPageDetails(communityId: community.id, infoId: info.id, onSuccess: { [weak self] info in
				self?.selectedInfo = info
				self?.showInfoPage = true
			})
			logTapInfo(community: community, info: info)
		}
	}

	func refreshInfoPages() {
		if let community = community {
			getInfoPages(community: community)
		}
	}

	private func logTapInfo(community: Community, info: Info) {
		Tracker.shared.logInfoEvent("keyInfo_open", community: community, info: info)
	}

	enum State {
		case loading, info
	}
}
