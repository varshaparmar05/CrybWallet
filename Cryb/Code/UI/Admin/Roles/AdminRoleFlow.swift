//
//  AdminRoleFlow.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 16/03/2022.
//

import SwiftUI

struct AdminRoleFlow: View {
	let roleList: [Role]
	let community: Community

	@State private var shouldGoToEditRole = false
	@State private var selectedRole: Role?

	var body: some View {
		VStack {
			AdminRolesView { role in
				selectedRole = role
				shouldGoToEditRole = true
			}

			NavigationLink(isActive: $shouldGoToEditRole, destination: {
				AdminEditRoleView(community: community, role: selectedRole)
			}, label: { EmptyView() })
		}
	}
}
