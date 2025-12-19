//
//  ChannelsSettingsFlow.swift
//  Cryb
//
//  Created by Sacha on 22/03/2022.
//

import SwiftUI

struct ChannelsSettingsFlow: View {
	let community: Community
	let repository: ChannelRepository
	@State private var shouldNavigate: Bool = false
	@State private var channelToEdit: Channel?

	var body: some View {
		VStack {
			ChannelsSettingScreen(
				community: community,
				repository: repository,
				didTapEditChannel: { channel in
					channelToEdit = channel
					shouldNavigate = true

				},
				didTapAddChannel: {
					channelToEdit = nil
					shouldNavigate = true
				}
			)
			NavigationLink(isActive: $shouldNavigate, destination: {
				ChannelsSettingsAddOrEditScreen(
					channelToEdit: channelToEdit,
					repository: repository,
					community: community
				)
			}, label: { EmptyView() })
		}
	}
}
