//
//  AdminMembersViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 15/03/2022.
//

import Foundation

final class AdminMembersViewModel: ObservableObject {
	private let store: CommunityStore

	@Published var community: Community
	@Published var searchText: String = ""
	@Published var members: [CommunityMember] = []
	@Published var isLoading = true

	init(community: Community, communityStore: CommunityStore) {
		self.community = community
		store = communityStore

		communityStore.getCommunityMembers(
			community.id,
			onError: { [weak self] error in
				self?.isLoading = false
				Logger.error("\(error.localizedDescription)")
			},
			onSuccess: { [weak self] members in
				self?.members = members
				self?.isLoading = false
			}
		)
	}

	func blockUser(member: CommunityMember) {
		store.blockCommunityMembers(communityId: community.id, memberId: member.id) { [weak self] in
			if let index = self?.members.firstIndex(of: member) {
				self?.members.remove(at: index)
			}
		}
		logDeleteMember(member: member)
	}

	private func logDeleteMember(member: CommunityMember) {
		Tracker.shared.logCommunityEvent("member_deleted", community: community, params: ["removed_member_id": member.id])
	}
}
