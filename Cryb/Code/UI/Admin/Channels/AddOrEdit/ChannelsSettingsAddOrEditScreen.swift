//
//  ChannelsSettingsAddOrEditScreen.swift
//  Cryb
//
//  Created by Sacha on 23/03/2022.
//

import SwiftUI

struct ChannelsSettingsAddOrEditScreen: View {
	let channelToEdit: Channel?
	@StateObject var viewModel: ChannelsSettingsAddOrEditViewModel

	init(
		channelToEdit: Channel?,
		repository: ChannelRepository,
		community: Community
	) {
		self.channelToEdit = channelToEdit
		_viewModel = StateObject(wrappedValue: ChannelsSettingsAddOrEditViewModel(repository: repository, community: community, channel: channelToEdit))
	}

	var body: some View {
		ChannelsSettingsAddOrEditView(
			channelName: $viewModel.channelName,
			channelToEdit: channelToEdit,
			community: viewModel.community,
			availableRoles: viewModel.roleItems,
			isSaveButtonEnabled: viewModel.isSaveButtonEnabled,
			didTapRoleItem: viewModel.roleItemTapped,
			didTapEditChannel: { completion in
				viewModel.editChannel(completion: completion)
			}, didTapAddChannel: { completion in
				viewModel.addChannel(completion: completion)
			})
			.onAppear {
				viewModel.refresh()
			}
	}
}
