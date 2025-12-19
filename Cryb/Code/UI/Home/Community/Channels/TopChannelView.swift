//
//  TopChannelView.swift
//  Cryb
//
//  Created by Sacha on 22/02/2022.
//

import SwiftUI

struct TopChannelView: View {
	let name: String
	let color: Color
	let image: String
	let unreadMesssages: Int
	let opacity: Double

	private var hasUnreadMessages: Bool { unreadMesssages > 0 }

	var body: some View {
		ZStack(alignment: .topTrailing) {
			VStack {
				ZStack {
					Rectangle()
						.frame(width: .infinity, height: 62)
						.foregroundColor(color.opacity(opacity))
						.cornerRadius(20)
						.padding(.top, 3)
					Image(image)
						.resizable()
						.scaledToFit()
						.frame(height: 34)
				}
				HStack(spacing: 7) {
					if hasUnreadMessages {
						Circle()
							.foregroundColor(color)
							.frame(width: 9, height: 9)
					}
					Text(name)
						.foregroundColor(Color(red: 22 / 255.0, green: 28 / 255.0, blue: 38 / 255.0))
						.font(hasUnreadMessages
							? R.font.karlaBold(size: 14)?.asFont
							: R.font.karlaRegular(size: 14)?.asFont)
						.lineLimit(1)
						.minimumScaleFactor(0.8)
				}
			}
			if hasUnreadMessages {
				ChannelViewBadge(number: unreadMesssages)
			}
		}
	}
}

struct TopChannelView_Previews: PreviewProvider {
	static var previews: some View {
		TopChannelView(
			name: "General",
			color: Color.blue,
			image: "GeneralChannelIcon",
			unreadMesssages: 21,
			opacity: 0.2
		)
		.previewLayout(.sizeThatFits)
	}
}
