//
//  TestData.swift
//  Cryb
//
//  Created by Sacha on 23/02/2022.
//

import Foundation
import SwiftUI

struct TestData {
	static let topChannelItems: [Channel] = [
		Channel(
			id: "General",
			name: "General",
			color: Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0),
			unreadMesssages: 21,
			image: "GeneralChannelIcon",
			isNew: false,
			isDefault: false,
			roles: []
		),
		Channel(
			id: "Announcements",
			name: "Announcements",
			color: Color(red: 221 / 255.0, green: 112 / 255.0, blue: 143 / 255.0),
			unreadMesssages: 123454,
			image: "AnnouncementsChannelIcon",
			isNew: false,
			isDefault: false,
			roles: []
		),
		Channel(
			id: "Random",
			name: "Random",
			color: Color(red: 63 / 255.0, green: 170 / 255.0, blue: 226 / 255.0),
			unreadMesssages: 0,
			image: "RandomChannelIcon",
			isNew: false,
			isDefault: false,
			roles: []
		)
	]

	static let channelItems: [Channel] = [
		Channel(
			id: "c01",
			name: "Events",
			color: Color(red: 0 / 255.0, green: 167 / 255.0, blue: 255 / 255.0),
			unreadMesssages: 0,
			image: nil,
			isNew: false,
			isDefault: false,
			roles: []
		),
		Channel(
			id: "c02",
			name: "FAQ",
			color: Color(red: 112 / 255.0, green: 57 / 255.0, blue: 245 / 255.0),
			unreadMesssages: 0,
			image: nil,
			isNew: false,
			isDefault: false,
			roles: []
		),
		Channel(
			id: "c03",
			name: "Giveaways",
			color: Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0),
			unreadMesssages: 0,
			image: nil,
			isNew: true,
			isDefault: false,
			roles: []
		),
		Channel(
			id: "c04",
			name: "Live",
			color: Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0),
			unreadMesssages: 8,
			image: nil,
			isNew: false,
			isDefault: false,
			roles: []
		),
		Channel(
			id: "c05",
			name: "Lounge",
			color: Color(red: 221 / 255.0, green: 112 / 255.0, blue: 143 / 255.0),
			unreadMesssages: 0,
			image: nil,
			isNew: false,
			isDefault: false,
			roles: []
		),
		Channel(
			id: "c06",
			name: "Support",
			color: Color(red: 63 / 255.0, green: 170 / 255.0, blue: 226 / 255.0),
			unreadMesssages: 0,
			image: nil,
			isNew: false,
			isDefault: false,
			roles: []
		)
	]
}
