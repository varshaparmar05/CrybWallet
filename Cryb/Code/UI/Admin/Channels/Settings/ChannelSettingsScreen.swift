//
//  ChannelSettingsScreen.swift
//  Cryb
//
//  Created by Sacha on 22/03/2022.
//

import Combine
import SwiftUI

struct ChannelsSettingScreen: View {
	let didTapEditChannel: (Channel) -> Void
	let didTapAddChannel: () -> Void
	@StateObject var viewModel: ChannelsSettingsViewModel

	init(community: Community,
	     repository: ChannelRepository,
	     didTapEditChannel: @escaping (Channel) -> Void,
	     didTapAddChannel: @escaping () -> Void) {
		_viewModel = StateObject(wrappedValue: ChannelsSettingsViewModel(community: community, repository: repository))
		self.didTapEditChannel = didTapEditChannel
		self.didTapAddChannel = didTapAddChannel
	}

	var body: some View {
		ChannelsSettingView(
			channels: viewModel.channels,
			isLoading: viewModel.isLoading,
			didTapEditChannel: didTapEditChannel,
			didTapAddChannel: didTapAddChannel
		)
		.onAppear {
			viewModel.refresh()
		}
	}
}

struct ChannelsSettingScreen_Previews: PreviewProvider {
	static var previews: some View {
		NavigationView {
			ChannelsSettingScreen(
				community: Community(
					id: "123",
					coin: Coin(id: "123", name: "Bitcoin", symbol: "B", logo: nil),
					cardColour: nil,
					membersCount: nil,
					description: nil,
					guidelines: nil,
					membersAvatar: nil
				),
				repository: FakeChannelRepository(),
				didTapEditChannel: { _ in },
				didTapAddChannel: {}
			)
		}
		.navigationViewStyle(StackNavigationViewStyle())
	}
}

class FakeChannelRepository: ChannelRepository {

	func addChannel(name: String, roles: [ChannelRole], community: Community) -> AnyPublisher<Channel, Error> {
		Just(Channel(id: "", name: "", color: .red, unreadMesssages: 0, image: nil, isNew: false, isDefault: false, chatServiceId: "", isDeveloperChannel: false, roles: []))
		.setFailureType(to: Error.self)
		.eraseToAnyPublisher()
	}
	
	func editChannel(channel: Channel, community: Community) -> AnyPublisher<Void, Error> {
		Just(())
		.setFailureType(to: Error.self)
		.eraseToAnyPublisher()
	}

	func fetchChannels(community: Community) -> AnyPublisher<[Channel], Error> {
		return Just([Channel(
			id: "123",
			name: "Developers Internal",
			color: Color.red,
			unreadMesssages: 0,
			image: nil,
			isNew: false,
			isDefault: false,
			roles: []
		)])
		.setFailureType(to: Error.self)
		.eraseToAnyPublisher()
	}

	func fetchChannelRoles(community: Community) -> AnyPublisher<[ChannelRole], Error> {
		return Just([
			ChannelRole(id: "user", name: "Everyone"),
			ChannelRole(id: "admin", name: "Admins"),
			ChannelRole(id: "devs", name: "Developers"),
			ChannelRole(id: "manager", name: "Managers"),
			ChannelRole(id: "guest", name: "Guests")
		])
		.setFailureType(to: Error.self)
		.eraseToAnyPublisher()
	}
}
