//
//  ChannelItem.swift
//  Cryb
//
//  Created by Sacha on 23/02/2022.
//

import Foundation
import SwiftUI

struct Channel: Identifiable {
	let id: String
	var name: String
	let color: Color
	let unreadMesssages: Int
	let image: String?
	let isNew: Bool
	let isDefault: Bool
	var chatServiceId: String = ""
	var isDeveloperChannel: Bool = false
	var roles: [ChannelRole]

	func copyChannel(with color: Color) -> Channel {
		var newChannel = Channel(
			id: id,
			name: name,
			color: color,
			unreadMesssages: unreadMesssages,
			image: image,
			isNew: isNew,
			isDefault: isDefault,
			roles: roles
		)
		newChannel.chatServiceId = chatServiceId
		newChannel.isDeveloperChannel = isDeveloperChannel
		return newChannel
	}
}

struct ChannelRole: Identifiable, Equatable {
	var id: String
	let name: String
}
