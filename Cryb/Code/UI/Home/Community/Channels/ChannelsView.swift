//
//  ChannelsView.swift
//  Cryb
//
//  Created by Sacha on 23/02/2022.
//

import SwiftUI

struct ChannelsView: View {
	@StateObject var viewModel: ChannelsViewModel
	let community: Community?
	let didTapChannelItem: (Channel) -> Void

	init(repository: ChannelRepository,
	     community: Community?,
	     didTapChannelItem: @escaping (Channel) -> Void) {
		_viewModel = StateObject(wrappedValue: ChannelsViewModel(repository: repository))
		self.community = community
		self.didTapChannelItem = didTapChannelItem
	}

	var body: some View {
		ChannelsContentView(
			topChannels: viewModel.topChannels,
			channels: viewModel.channels,
			developerChannels: viewModel.developerChannels,
			noChannels: viewModel.noChannels,
			didTapChannelItem: didTapChannelItem,
			isLoaded: viewModel.loaded
		)
		.redacted(reason: viewModel.loaded ? .init() : .placeholder)
		.onAppear {
			if let community = community {
				viewModel.fetchChannels(for: community)
			}
		}
	}
}
