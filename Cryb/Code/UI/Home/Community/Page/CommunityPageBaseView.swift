//
//  CommunityPageBaseView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 03/03/2022.
//

import SwiftUI

struct CommunityPageBaseView: View {
	private let community: Community
	private let pageType: PageType
	private let onTapClose: () -> Void
	private let onNext: () -> Void

	init(community: Community,
	     pageType: PageType,
	     onTapClose: @escaping () -> Void,
	     onNext: @escaping () -> Void) {
		self.community = community
		self.pageType = pageType
		self.onTapClose = onTapClose
		self.onNext = onNext
	}

	var body: some View {
		VStack {
			HStack {
				Spacer()
				Button(action: onTapClose, label: {
					R.image.closeLight.image
				})
				.padding(.trailing, 18)
			}.padding(.top, safeAreaInsets?.top)
			Spacer()
			VStack(spacing: 0) {
				ImageView(imageURL: community.coin.logo?.image?.medium)
					.frame(width: 82, height: 82)
					.padding(.top, 35)

				StyledText(community.coin.name ?? "", font: R.font.karlaBold(size: 22))
					.padding(.top, 19)

				HStack(spacing: 0) {
					StyledText("\(community.membersCount ?? 0)", font: R.font.karlaBold(size: 15))
						.padding(.leading, 12)

					StyledText("Members", font: R.font.karlaRegular(size: 15))
						.padding(.leading, 5)
				}
				.padding(.top, 7)

				if let description = community.description {
					StyledText(description)
						.multilineTextAlignment(.center)
						.lineLimit(4)
						.padding(.top, 22)
						.padding(.horizontal, 34)
				}

				switch pageType {
				case let .join(onTapGuidelines):
					VStack(spacing: 0) {
						Spacer()
						SwipeButton(text: "Swipe to Enter", action: {
							onNext()
						})
						.padding(.horizontal, 20)

						StyledText("Read the Community Guidelines", font: UIFont.appFont(weight: .bold), isUnderlined: true)
							.multilineTextAlignment(.center)
							.padding(.top, 39)
							.padding(.bottom, safeAreaInsets?.bottom)
							.onTapGesture {
								onTapGuidelines()
							}
					}
				default:
					VStack(spacing: 0) {
						Spacer()
						LargeCapsuleButton("Community Guidelines", style: .gradient, action: onNext)
							.padding(.horizontal, 20)

						StyledText("Before you can join this community you must read the community guidelines.")
							.multilineTextAlignment(.center)
							.padding(.top, 18)
							.padding(.bottom, safeAreaInsets?.bottom)
							.padding(.horizontal, 34)
					}
				}
			}
			.frame(height: 466)
			.background(R.color.white.color)
			.clipShape(RoundedCorner(radius: 20, corners: [.topLeft, .topRight]))
		}
		.background(background)
		.ignoresSafeArea()
	}

	var background: some View {
		ZStack {
			if let color = community.cardColour {
				Color(hex: color)
			}
			ImageView(imageURL: community.coin.logo?.image?.original)
				.scaledToFill()
				.blur(radius: 10)
		}
	}

	enum PageType {
		case basic, invite(friend: String), join(onTapGuidelines: () -> Void)
	}
}

struct CommunityPageBaseView_Previews: PreviewProvider {
	static var previews: some View {
		Group {
			CommunityPageBaseView(
				community: CommunityPreviewData.communityWithColor, pageType: .basic,
				onTapClose: {}, onNext: {}
			)

			CommunityPageBaseView(
				community: CommunityPreviewData.communityWithColor, pageType: .join(onTapGuidelines: {}),
				onTapClose: {}, onNext: {}
			)
		}
	}
}
