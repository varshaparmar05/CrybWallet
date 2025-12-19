//
//  CommunityGuidelinesView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 03/03/2022.
//

import SwiftUI

struct CommunityGuidelinesView: View {
	let community: Community
	let onTapClose: () -> Void
	let onTapContinue: () -> Void

	var body: some View {
		VStack(spacing: 0) {
			header
				.padding(.horizontal, 15)

			if let description = community.description {
				StyledText(description)
					.padding(.top, 27)
					.padding(.horizontal, 17)
			} else {
				Spacer()
			}

			if let guidelines = community.guidelines {
				RichText(text: guidelines, showBackground: true)
			} else {
				Spacer()
			}

			LargeCapsuleButton("Agree and Continue", style: .gradient, action: onTapContinue)
				.padding(.top, 15)
				.padding(.bottom, safeAreaInsets?.bottom)
				.padding(.horizontal, 20)
		}.background(R.color.white.color)
	}

	private var header: some View {
		HStack(spacing: 0) {
			ImageView(imageURL: community.coin.logo?.image?.medium)
				.frame(width: 31, height: 31)

			StyledText(community.coin.name ?? "", font: R.font.karlaBold(size: 16)!)
				.padding(.leading, 8)
			Spacer()
			Button(action: onTapClose, label: {
				R.image.closeDark.image
			})
		}
	}
}

struct CommunityGuidelinesView_Previews: PreviewProvider {
	static var previews: some View {
		CommunityGuidelinesView(
			community: CommunityPreviewData.communityWithColor,
			onTapClose: {},
			onTapContinue: {}
		)
		CommunityGuidelinesView(
			community: CommunityPreviewData.communityWithoutColor,
			onTapClose: {},
			onTapContinue: {}
		)
	}
}
