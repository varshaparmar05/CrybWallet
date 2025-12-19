//
//  AdminInfoFlow.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 10/03/2022.
//

import SwiftUI

struct AdminInfoFlow: View {
	let communityStore: CommunityStore
	let community: Community

	@State private var shouldGoToEditInfo = false
	@State private var selectedInfo: Info?

	var body: some View {
		VStack {
			AdminInfoView(community: community, communityStore: communityStore) { info in
				selectedInfo = info
				shouldGoToEditInfo = true
			}

			NavigationLink(isActive: $shouldGoToEditInfo, destination: {
				AdminEditInfoView(info: selectedInfo, community: community, communityStore: communityStore)
			}, label: { EmptyView() })
		}
	}
}
