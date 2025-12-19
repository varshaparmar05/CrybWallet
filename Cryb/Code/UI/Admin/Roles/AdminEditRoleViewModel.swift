//
//  AdminEditRoleViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 01/04/2022.
//

import Foundation

final class AdminEditRoleViewModel: ObservableObject {
	let isRoleCreation: Bool
	var role: Role?
	let community: Community?

	@Published var title: String = ""
	@Published var searchText: String = ""
	@Published var showArchiveConfirmDialog: Bool = false

	@Published var members = CommunityPreviewData.memberList
	@Published var addedMembers: [CommunityMember] = []

	init(role: Role?, community: Community?) {
		self.role = role
		self.community = community
		title = role?.displayName ?? ""
		isRoleCreation = role == nil
	}

	func saveRole(onSuccess: () -> Void) {
		logCreateRole()
		onSuccess()
	}

	func deleteRole() {
		if let community = community, let role = role {
			Tracker.shared.logCommunityEvent("role_archived", community: community, params: ["role_name": role.displayName])
		}
	}

	private func logCreateRole() {
		if let community = community, isRoleCreation {
			Tracker.shared.logCommunityEvent("role_created", community: community, params: ["role_name": title])
		}
	}
}
