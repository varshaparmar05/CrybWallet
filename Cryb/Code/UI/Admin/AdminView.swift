//
//  CommunityManagementView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 18/02/2022.
//

import SwiftUI

struct AdminView: View {
	@StateObject private var viewModel: AdminViewModel
	private var showAdminSettings: Binding<Bool>
	private var onTapSetting: (AdminFlowState) -> Void

	init(community: Community, communityStore: CommunityStore, showSettings: Binding<Bool>, onTapSetting: @escaping (AdminFlowState) -> Void) {
		_viewModel = StateObject(wrappedValue: AdminViewModel(community: community, communityStore: communityStore))
		showAdminSettings = showSettings
		self.onTapSetting = onTapSetting
	}

	var body: some View {
		VStack(spacing: 0) {
			header

			if viewModel.isLoading {
				Spacer()
				ProgressView()
			} else {
				StyledText("As an admin for this project's community you can update the following options.")
					.padding(.top, 21)
					.padding(.horizontal, 20)

				optionButtonList
					.padding(.top, 38)
			}
			Spacer()
		}
	}

	var header: some View {
		HStack(spacing: 0) {
			ImageView(imageURL: viewModel.community.coin.logo?.image?.medium)
				.frame(width: 33, height: 33)
				.padding(.leading, 12)
			StyledText(viewModel.community.coin.name ?? "", font: R.font.karlaBold(size: 16)!)
				.padding(.leading, 8)
			Spacer()
			Button(action: {
				showAdminSettings.wrappedValue = false
			}, label: {
				R.image.closeDark.image
			})
			.padding(.trailing, 18)
		}
	}

	var optionButtonList: some View {
		VStack(spacing: 12) {
			ItemButton(leadingIcon: R.image.channels.image, leadingText: "Channels") {
				onTapSetting(.channels)
			}
			ItemButton(leadingIcon: R.image.roles.image, leadingText: "Roles") {
				onTapSetting(.roles)
			}
			ItemButton(leadingIcon: R.image.members.image, leadingText: "Members") {
				onTapSetting(.members)
			}
			ItemButton(leadingIcon: R.image.guidelines.image, leadingText: "Guidelines") {
				onTapSetting(.guidelines)
			}
			ItemButton(leadingIcon: R.image.info.image, leadingText: "Key Information") {
				onTapSetting(.info)
			}
		}.padding(.horizontal, 12)
	}
}
