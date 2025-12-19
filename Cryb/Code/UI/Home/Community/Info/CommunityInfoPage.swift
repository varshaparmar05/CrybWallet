//
//  CommunityInfoPage.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 14/03/2022.
//

import NukeUI
import SwiftUI

struct CommunityInfoPage: View {
	let community: Community
	let info: Info?

	@Binding var showAdminSettings: Bool

	var body: some View {
		CommunityInfoPageContent(community: community, info: info, onTapClose: {
			showAdminSettings = false
		})
	}
}

struct CommunityInfoPageContent: View {
	let community: Community
	let info: Info?
	let onTapClose: () -> Void

	var body: some View {
		VStack(spacing: 0) {
			header
			VStack(spacing: 0) {
				infoHeader
				RichText(
					text: info?.body,
					showBackground: false
				)
				.padding(.horizontal, 4)
			}
			.padding(.top, 17)
		}
		.navigationBarTitleDisplayMode(.inline)
	}

	var infoHeader: some View {
		HStack(spacing: 0) {
			if let authorAvatar = info?.creator?.avatar?.image?.small {
				ImageView(imageURL: authorAvatar)
					.frame(width: 40, height: 40)
					.clipShape(Circle())
					.scaledToFill()
					.padding(.trailing, 12)
			}
			VStack(alignment: .leading, spacing: 0) {
				StyledText(
					info?.creator?.username ?? "",
					font: UIFont.appFont(size: 16, weight: .bold),
					color: community.cardColour.isBlanked ? R.color.lightBlack.color : Color(hex: community.cardColour!)
				)
				StyledText("Admin")
					.padding(.top, 3)
			}
			Spacer()
		}
		.padding(.horizontal, 24)
	}

	var header: some View {
		VStack(spacing: 0) {
			HStack(spacing: 0) {
				if let coinIcon = community.coin.logo?.image?.small {
					ImageView(imageURL: coinIcon)
						.frame(width: 31, height: 31)
				}
				VStack(alignment: .leading, spacing: 0) {
					StyledText(info?.title ?? "", font: UIFont.appFont(size: 16, weight: .bold))

					StyledText(
						"Updated \(info?.lastUpdate?.timeSinceNow ?? "0 days ago")",
						font: UIFont.appFont(size: 13),
						color: R.color.lightBlack.color.opacity(0.4)
					)
					.padding(.top, 3)
				}
				.padding(.leading, 12)
				Spacer()
				Button(action: onTapClose, label: {
					R.image.closeDark.image
				})
			}
			.padding(.horizontal, 21)
			Divider()
				.frame(height: 2)
				.padding(.top, 21)
		}
		.padding(.top, 25)
	}
}

struct CommunityInfoPageContent_Previews: PreviewProvider {
	static var previews: some View {
		CommunityInfoPageContent(community: CommunityPreviewData.communityWithColor, info: CommunityPreviewData.info3) {}

		CommunityInfoPageContent(community: CommunityPreviewData.communityWithColor, info: CommunityPreviewData.info3) {}
	}
}
