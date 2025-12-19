//
//  ChannelViewBadge.swift
//  Cryb
//
//  Created by Sacha on 22/02/2022.
//

import SwiftUI

struct ChannelViewBadge: View {
	let number: Int

	var body: some View {
		Circle()
			.frame(width: 26, height: 26, alignment: Alignment.topTrailing)
			.foregroundColor(R.color.orange.color)
			.overlay(
				Text("\(number)")
					.foregroundColor(Color.white)
					.font(R.font.karlaBold(size: 13)?.asFont)
					.minimumScaleFactor(0.1)
					.padding(.horizontal, 2)
					.lineLimit(1)
			)
	}
}

struct ChannelViewBadge_Previews: PreviewProvider {
	static var previews: some View {
		Group {
			ChannelViewBadge(number: 1)
			ChannelViewBadge(number: 12)
			ChannelViewBadge(number: 154)
			ChannelViewBadge(number: 110092)
		}
		.previewLayout(.sizeThatFits)
	}
}
