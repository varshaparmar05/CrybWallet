//
//  DiscoverCarousel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 17/03/2022.
//

import SwiftUI
import CardCarousel

struct DiscoverCarousel: View {
	let communities: [DisplayCommunity]
	let onTapJoinCommunity: (Community) -> Void

	var body: some View {
		Carousel(communities, id: \.self, isLooping: true, content: { community in
			CommunityCard(
				community: community,
				onTapJoin: {
					onTapJoinCommunity(community.community)
				}
			)
		})
	}
}

struct DiscoverCarousel_Previews: PreviewProvider {
	static var previews: some View {
		DiscoverCarousel(communities: CommunityPreviewData.communityList.map { DisplayCommunity(community: $0, isJoined: false) }, onTapJoinCommunity: { _ in })
	}
}

struct CommunityCard: View {
	let community: DisplayCommunity
	let onTapJoin: () -> Void

	var body: some View {
		VStack(spacing: 0) {
			communityIcon
				.padding(.top, 50)

			StyledText(community.community.coin.name ?? "", font: R.font.karlaBold(size: 20), color: textColor)
				.padding(.top, 24)

			Spacer()

			communityDetails
				.padding(.top, 37)

			joinButton
				.padding(.top, 45)
		}
		.frame(width: 267, height: 387)
		.background(background)
		.clipShape(cardShape)
		.if(community.community.cardColour == nil && !community.isJoined) {
			$0.shadow(radius: 10)
		}
	}

	private var communityIcon: some View {
		ZStack {
			ImageView(imageURL: community.community.coin.logo?.image?.original)
				.frame(width: 80, height: 80)
				.clipShape(Circle())
				.if(community.isJoined) {
					$0.overlay(Circle().strokeBorder(R.color.white.color, lineWidth: 2))
				}
			if community.isJoined {
				R.image.checkmark.image
					.frame(width: 27, height: 27)
					.padding(.leading, 65)
					.padding(.bottom, 55)
			}
		}
	}

	private var communityDetails: some View {
		VStack {
			HStack(spacing: 0) {
				communityAvatars

				StyledText("\(community.community.membersCount ?? 0)", font: UIFont.appFont(size: 20, weight: .bold), color: textColor)
					.padding(.leading, 12)

				StyledText("Members", font: UIFont.appFont(size: 13), color: textColor)
					.padding(.leading, 5)
			}
		}
	}

	private var communityAvatars: some View {
		ZStack {
			if let avatars = community.community.membersAvatar {
				ForEach(Array(avatars.enumerated()), id: \.element) { index, avatar in
					let padding: CGFloat = .init(10 * index)
					ImageView(imageURL: avatar.image?.small)
						.frame(width: 22, height: 22)
						.clipShape(Circle())
						.padding(.leading, padding)
				}
			}
		}
	}

	private var joinButton: some View {
		let text = StyledText(
			community.isJoined ? "Joined" : "Join Community",
			font: R.font.karlaBold(size: 15), color: buttonTextColor
		)
		.frame(width: 213, height: 54)
		.background(buttonBackground)
		.clipShape(Capsule())
		.padding(.bottom, 23)
		return Group {
			if community.isJoined {
				text
			} else {
				Button {
					onTapJoin()
				} label: {
					text
				}
			}
		}
	}

	private var buttonTextColor: Color {
		if community.community.cardColour.isBlanked || community.isJoined {
			return R.color.white.color
		} else {
			return Color(hex: community.community.cardColour!)
		}
	}

	private var buttonBackground: some View {
		Group {
			if community.isJoined {
				Capsule().strokeBorder(sidewayGradient, lineWidth: 2)
			} else if community.community.cardColour.isBlanked {
				linearGradientColor
			} else {
				R.color.white.color
			}
		}
	}

	private var background: some View {
		VStack {
			if community.isJoined {
				R.color.lightBlack.color
			} else if community.community.cardColour.isBlanked {
				let colors = gradientColor.map { color in color.opacity(0.2) }
				let gradient = LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
				cardShape
					.stroke(gradient, lineWidth: 4)
					.background(cardShape.fill(R.color.white.color))
			} else {
				Color(hex: community.community.cardColour!)
			}
		}
	}

	private var cardShape: some Shape {
		RoundedRectangle(cornerRadius: 30)
	}

	private var textColor: Color {
		if community.community.cardColour.isBlanked && !community.isJoined {
			return R.color.black.color
		} else {
			return R.color.white.color
		}
	}
}

struct CommunityCard_Previews: PreviewProvider {
	static var previews: some View {
		Group {
			CommunityCard(
				community: DisplayCommunity(community: CommunityPreviewData.communityWithColor, isJoined: false), onTapJoin: {}
			)
			CommunityCard(
				community: DisplayCommunity(community: CommunityPreviewData.communityWithoutColor, isJoined: false), onTapJoin: {}
			)

			CommunityCard(
				community: DisplayCommunity(community: CommunityPreviewData.communityJoined, isJoined: true), onTapJoin: {}
			)
		}
	}
}
