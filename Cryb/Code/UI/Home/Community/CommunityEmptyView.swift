//
//  CommunityEmptyView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 23/03/2022.
//

import SwiftUI

struct CommunityEmptyView: View {
	let onTapDiscover: () -> Void

	var body: some View {
		VStack(spacing: 0) {
			R.image.noCommunity.image
				.offset(x: -15, y: 0)

			StyledText("It’s quiet in here", font: UIFont.appFont(size: 18, weight: .bold))
				.padding(.top, 18)

			StyledText("Looks like you haven’t joined any communities yet.", font: UIFont.appFont(size: 13))
				.padding(.top, 2)
				.padding(.horizontal, 16)

			SmallCapsuleButton("Discover", style: .gradient, font: UIFont.appFont(size: 14, weight: .bold), width: 128, height: 40) {
				onTapDiscover()
			}
			.padding(.top, 18)
		}
	}
}
