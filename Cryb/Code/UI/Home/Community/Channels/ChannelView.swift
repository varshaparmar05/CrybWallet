//
//  ChannelView.swift
//  Cryb
//
//  Created by Sacha on 22/02/2022.
//

import SwiftUI

struct ChannelView: View {
	let name: String
	let color: Color
	let unreadMesssages: Int
	let opacity: Double
	let isNew: Bool

	private var hasUnreadMessages: Bool { unreadMesssages > 0 }

	var body: some View {
		ZStack(alignment: .topTrailing) {
			ZStack {
				Rectangle()
					.frame(height: 62)
					.foregroundColor(isNew ? Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0) : color.opacity(opacity))
					.cornerRadius(20)
				HStack(spacing: 8) {
					if hasUnreadMessages {
						Circle()
							.foregroundColor(isNew ? .white : color)
							.frame(width: 9, height: 9)
					}
					StyledText(
						name,
						font: UIFont.appFont(size: 14, weight: hasUnreadMessages || isNew ? .bold : .regular),
						color: isNew ? .white : Color(red: 22 / 255.0, green: 28 / 255.0, blue: 38 / 255.0)
					)
					.lineLimit(1)
					.minimumScaleFactor(0.8)
					Spacer()
					if isNew {
						StyledText("New", font: UIFont.appFont(size: 13), style: .gradient)
							.padding(.horizontal, 10)
							.padding(.vertical, 8)
							.background(Capsule().fill(.white))
					}
				}
				.padding(.leading, 13)
				.padding(.trailing, 7)
			}
			.padding(.top, 10)
			if hasUnreadMessages {
				ChannelViewBadge(number: unreadMesssages)
			}
		}
	}
}

// MARK: - API

@available(iOS 13.0, OSX 10.15, tvOS 13.0, watchOS 6.0, *)
extension View {
	public func foreground<Overlay: View>(_ overlay: Overlay) -> some View {
		self.overlay(overlay).mask(self)
	}
}

struct ChannelView_Previews: PreviewProvider {
	static var previews: some View {
		Group {
			ChannelView(
				name: "Events",
				color: Color.blue,
				unreadMesssages: 21,
				opacity: 0.2,
				isNew: false
			)
			.previewLayout(.sizeThatFits)
			ChannelView(
				name: "Lounge",
				color: Color.red,
				unreadMesssages: 0,
				opacity: 0.2,
				isNew: true
			)
			.previewLayout(.sizeThatFits)
		}
	}
}
