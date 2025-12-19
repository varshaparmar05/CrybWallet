//
//  AdminFlow.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 10/03/2022.
//

import SwiftUI

struct AdminFlow: View {
	let communityStore: CommunityStore
	let community: Community
	let channelRepository: ChannelRepository

	var showSettings: Binding<Bool>

	@State private var flowState: AdminFlowState = .channels
	@State private var shouldNavigate: Bool = false

	var body: some View {
		NavigationView {
			VStack {
				AdminView(community: community, communityStore: communityStore, showSettings: showSettings) { state in
					flowState = state
					shouldNavigate = true
				}
				.navigationBarHidden(true)

				NavigationLink(isActive: $shouldNavigate, destination: {
					switch flowState {
					case .channels:
						ChannelsSettingsFlow(community: community, repository: channelRepository)
					case .roles:
						AdminRoleFlow(roleList: CommunityPreviewData.roleList, community: community)
					case .members:
						AdminMembersView(community: community, store: communityStore)
					case .guidelines:
						AdminEditGuidelinesView(community: community, store: communityStore)
					case .info:
						AdminInfoFlow(communityStore: communityStore, community: community)
					}
				}, label: { EmptyView() })
			}
		}
		.navigationViewStyle(StackNavigationViewStyle())
	}
}

enum AdminFlowState: Equatable {
	case channels, roles, members, guidelines, info
}
