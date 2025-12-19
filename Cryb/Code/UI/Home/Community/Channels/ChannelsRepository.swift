//
//  ChannelsRepository.swift
//  Cryb
//
//  Created by Sacha on 23/02/2022.
//

import Combine
import Foundation

protocol ChannelRepository {
	func fetchChannels(community: Community) -> AnyPublisher<[Channel], Error>
	func fetchChannelRoles(community: Community) -> AnyPublisher<[ChannelRole], Error>
	func addChannel(name: String, roles: [ChannelRole], community: Community) -> AnyPublisher<Channel, Error>
	func editChannel(channel: Channel, community: Community) -> AnyPublisher<Void, Error>
}
