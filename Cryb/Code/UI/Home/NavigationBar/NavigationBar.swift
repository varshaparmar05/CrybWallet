//
//  NavBar.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 11/02/2022.
//

import SwiftUI

struct NavigationBar: View {
	let navState: NavState
	let onClickTab: (NavState) -> Void

	var body: some View {
		ZStack {
			R.color.white.color
			HStack {
				communityButton
				Spacer()
				discoverButton
				Spacer()
				walletButton
				Spacer()
				profileButton
			}
			.padding(.horizontal, 30)
			.padding(.bottom, 34)
		}
		.frame(height: 96)
		.clipShape(
			RoundedCorner(radius: 30, corners: [.topLeft, .topRight])
		)
	}

	private var communityButton: some View {
		NavigationTab(
			isSelected: navState == .community,
			iconSelected: R.image.communityIconActive.image,
			iconUnselected: R.image.communityIconInactive.image,
			title: "Community"
		)
		.onTapGesture { onClickTab(.community) }
	}

	private var discoverButton: some View {
		NavigationTab(
			isSelected: navState == .discover,
			iconSelected: R.image.discoverIconActive.image,
			iconUnselected: R.image.discoverIconInactive.image,
			title: "Discover"
		)
		.onTapGesture { onClickTab(.discover) }
	}

	private var walletButton: some View {
		NavigationTab(
			isSelected: navState == .wallet,
			iconSelected: R.image.walletIconActive.image,
			iconUnselected: R.image.walletIconInactive.image,
			title: "Wallet"
		)
		.onTapGesture { onClickTab(.wallet) }
	}

	private var profileButton: some View {
		NavigationTab(
			isSelected: navState == .profile,
			iconSelected: R.image.profileIconActive.image,
			iconUnselected: R.image.profileIconInactive.image,
			title: "Profile"
		)
		.onTapGesture { onClickTab(.profile) }
	}
}

struct NavigationBar_Previews: PreviewProvider {
	static var previews: some View {
		ZStack(alignment: .bottom) {
			Color.red
			NavigationBar(navState: .wallet, onClickTab: { _ in })
		}
	}
}

struct NavigationTab: View {
	let isSelected: Bool
	let iconSelected: Image
	let iconUnselected: Image
	let title: String

	var icon: Image {
		return isSelected ? iconSelected : iconUnselected
	}

	var body: some View {
		VStack(spacing: 2) {
			icon
				.frame(width: 25, height: 25)
				.padding(.top, 17)

			StyledText(title, font: R.font.karlaRegular(size: 12), color: textColor)
				.padding(.top, 9)
		}
	}

	var textColor: Color {
		return isSelected ? R.color.crybBlue.color : R.color.black.color.opacity(0.6)
	}
}

enum NavState {
	case community
	case discover
	case wallet
	case profile
}
