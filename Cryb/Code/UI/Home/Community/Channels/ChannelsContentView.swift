//
//  ChannelsContentView.swift
//  Cryb
//
//  Created by Sacha on 22/02/2022.
//

import SwiftUI

struct ChannelsContentView: View {
	let topChannels: [Channel]
	let channels: [Channel]
	let developerChannels: [Channel]
	let noChannels: Bool
	let didTapChannelItem: (Channel) -> Void
	let isLoaded: Bool

	private let columns = [
		GridItem(.flexible()),
		GridItem(.flexible())
	]

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 40) {
				HStack(spacing: 8) {
					ForEach(topChannels) { item in
						Button(action: {
							didTapChannelItem(item)
						}, label: {
							TopChannelView(
								name: item.name,
								color: item.color,
								image: item.image ?? "",
								unreadMesssages: item.unreadMesssages,
								opacity: 0.2
							).fillMaxWidth()
						})
						.disabled(!isLoaded)
					}
				}
				.padding(.horizontal, 18)

				section(name: "All Channels", channels: channels)
				section(name: "Developer Channels", channels: developerChannels)

				if noChannels {
					Spacer()
					Text("No channels yet")
					Spacer()
				}
			}
			.padding(.top, 30)
		}
	}

	@ViewBuilder func section(name: String, channels: [Channel]) -> some View {
		if !channels.isEmpty {
			VStack(alignment: .leading) {
				StyledText(name)

				LazyVGrid(columns: columns, spacing: 3) {
					ForEach(channels) { item in
						Button(action: {
							didTapChannelItem(item)
						}, label: {
							ChannelView(
								name: item.name,
								color: item.color,
								unreadMesssages: item.unreadMesssages,
								opacity: 0.2,
								isNew: item.isNew
							)
						})
						.disabled(!isLoaded)
					}
				}
				Spacer()
			}
			.padding(.horizontal, 18)
		}
	}
}

extension View {
	func fillMaxWidth() -> some View {
		ZStack {
			Rectangle()
				.fill(Color.clear)
			self
		}
	}
}

struct ChannelsContentView_Previews: PreviewProvider {
	static var previews: some View {
		ChannelsContentView(
			topChannels: TestData.topChannelItems,
			channels: TestData.channelItems,
			developerChannels: TestData.channelItems,
			noChannels: false,
			didTapChannelItem: { _ in },
			isLoaded: false
		)
	}
}
