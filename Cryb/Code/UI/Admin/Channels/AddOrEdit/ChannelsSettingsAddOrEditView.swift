//
//  ChannelsSettingsAddOrEditView.swift
//  Cryb
//
//  Created by Sacha on 22/03/2022.
//

import SwiftUI

struct ChannelRoleItem: Identifiable {
	var id: String { role.id }
	let role: ChannelRole
	let isSelected: Bool
}

struct ChannelsSettingsAddOrEditView: View {
	@Environment(\.presentationMode) private var presentationMode

	@Binding var channelName: String
	let channelToEdit: Channel?
	let community: Community
	let availableRoles: [ChannelRoleItem]
	let isSaveButtonEnabled: Bool
	let didTapRoleItem: (ChannelRoleItem) -> Void
	let didTapEditChannel: (@escaping () -> Void) -> Void
	let didTapAddChannel: (@escaping () -> Void) -> Void

	@State var isEveryOneSelected = false
	@State var isAdminsSelected = false
	@State var isDevelopersSelected = false
	@State var isManagersSelected = false
	@State var isGuestsSelected = false

	var body: some View {
		VStack(alignment: .leading, spacing: 0) {
			Text("Assign Roles to this Channel")
				.kerning(-0.2)
				.font(Font(UIFont.appFont(size: 13)))
				.padding(.leading, 5)
				.padding(.top, 50)

			if availableRoles.isEmpty {
				Spacer()
				HStack {
					Spacer()
					ProgressView()
					Spacer()
				}
				Spacer()
			}

			WrappingHStack(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 10) {
				ForEach(availableRoles) { item in
					Button(action: {
						didTapRoleItem(item)
					},
								 label: {
						Chip(text: item.role.name, selected: item.isSelected)
							.fixedSize()
					}).buttonStyle(.plain)
				}
			}
			.padding(.top, 20)
			Spacer()
			LargeCapsuleButton("Save Channel", style: .gradient) {
				if channelToEdit == nil {
					didTapAddChannel {
						presentationMode.wrappedValue.dismiss()
					}
				} else {
					didTapEditChannel {
						presentationMode.wrappedValue.dismiss()
					}
				}
			}
			.disabled(!isSaveButtonEnabled)
			.opacity(isSaveButtonEnabled ? 1 : 0.5)
		}
		.padding(.horizontal, 12)
		.navigationBarBackButtonHidden(true)
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItemGroup(placement: .navigationBarLeading) {
				Button(action: {
					presentationMode.wrappedValue.dismiss()
				}, label: {
					R.image.backArrow.image
				})
				Text("#")
					.font(UIFont.appFont(size: 16, weight: .bold).asFont)
					.foregroundColor(R.color.lightBlack.color)
				TextField("Type a Channel Name", text: $channelName)
					.font(UIFont.appFont(size: 16, weight: .bold).asFont)
					.foregroundColor(R.color.lightBlack.color)
			}
		}
	}
}

struct ChannelsSettingsAddOrEditView_Previews: PreviewProvider {
	static var previews: some View {
		NavigationView {
			ChannelsSettingsAddOrEditView(
				channelName: .constant("Test"),
				channelToEdit: nil, community: CommunityPreviewData.communityJoined,
				availableRoles: [
					ChannelRoleItem(role: ChannelRole(id: "user", name: "Everyone"), isSelected: false),
					ChannelRoleItem(role: ChannelRole(id: "admin", name: "Admins"), isSelected: true),
					ChannelRoleItem(role: ChannelRole(id: "devs", name: "Developers"), isSelected: true),
					ChannelRoleItem(role: ChannelRole(id: "manager", name: "Managers"), isSelected: false),
					ChannelRoleItem(role: ChannelRole(id: "guest", name: "Guests"), isSelected: false)
				],
				isSaveButtonEnabled: false,
				didTapRoleItem: { _ in },
				didTapEditChannel: { _ in },
				didTapAddChannel: { _ in }
			)
		}
	}
}
