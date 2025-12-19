//
//  MembersSettingView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 18/02/2022.
//

import SwiftUI

struct AdminMembersView: View {
	@Environment(\.presentationMode) private var presentationMode
	@StateObject private var viewModel: AdminMembersViewModel

	init(community: Community, store: CommunityStore) {
		_viewModel = StateObject(wrappedValue: AdminMembersViewModel(community: community, communityStore: store))
	}

	var body: some View {
		AdminMembersContentView(
			community: viewModel.community,
			members: viewModel.members,
			searchText: $viewModel.searchText,
			isLoading: viewModel.isLoading,
			onTapDelete: viewModel.blockUser
		)
		.navigationBarBackButtonHidden(true)
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItemGroup(placement: .navigationBarLeading) {
				Button(action: {
					withAnimation {
						presentationMode.wrappedValue.dismiss()
					}
				}, label: {
					R.image.backArrow.image
				})
				StyledText("Members", font: UIFont.appFont(size: 16, weight: .bold), color: R.color.lightBlack.color)
			}
		}
	}
}

struct AdminMembersContentView: View {
	let community: Community
	let members: [CommunityMember]
	@Binding var searchText: String
	let isLoading: Bool
	let onTapDelete: (CommunityMember) -> Void

	var body: some View {
		VStack(spacing: 0) {
			StyledText(
				"View and manage the users currently members of your community.",
				font: UIFont.appFont(size: 13),
				color: R.color.lightBlack.color
			)
			.multilineTextAlignment(.leading)
			.padding(.top, 9)
			.padding(.bottom, 31)

			if isLoading {
				Spacer()
				ProgressView()
				Spacer()
			} else {
				ScrollView {
					ForEach(members) { member in
						ItemView(
							imageUrl: member.user?.avatar?.image?.small,
							text: member.user?.username ?? "",
							icon: R.image.closeDark.image,
							enableIconTap: true,
							onTapIcon: { onTapDelete(member) }
						)
						.padding(.top, 18)
					}
				}
			}
		}
	}
}

struct AdminMembersView_Previews: PreviewProvider {
	static var previews: some View {
		AdminMembersContentView(community: CommunityPreviewData.communityWithColor, members: CommunityPreviewData.memberList, searchText: .constant(""), isLoading: false) { _ in }

		AdminMembersContentView(community: CommunityPreviewData.communityWithColor, members: CommunityPreviewData.memberList, searchText: .constant(""), isLoading: true) { _ in }
	}
}
