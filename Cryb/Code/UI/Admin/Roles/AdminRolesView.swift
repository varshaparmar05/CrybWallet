//
//  RolesSettingsView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 18/02/2022.
//

import SwiftUI

struct AdminRolesView: View {
	@Environment(\.presentationMode) private var presentationMode

	let onTapRole: (Role?) -> Void

	var body: some View {
		AdminRolesContentView(onTapRole: onTapRole)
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
					StyledText("Roles", font: UIFont.appFont(size: 16, weight: .bold), color: R.color.lightBlack.color)
				}
			}
	}
}

struct AdminRolesContentView: View {
	let onTapRole: (Role?) -> Void

	var body: some View {
		VStack(alignment: .leading, spacing: 0) {
			StyledText("View and manage roles and which users are assigned to them.", font: UIFont.appFont(size: 13))
				.multilineTextAlignment(.leading)
				.padding(.horizontal, 17)
				.padding(.top, 9)

			ScrollView {
				section(
					title: "Default",
					roles: [CommunityPreviewData.adminRole],
					onTapRole: onTapRole
				)

				section(
					title: "Added",
					roles: CommunityPreviewData.roleList,
					onTapRole: onTapRole
				)
			}
			.padding(.top, 29)

			LargeCapsuleButton("Add Role", style: .gradient) {
				onTapRole(nil)
			}
			.padding(.horizontal, 12)
		}
	}

	private func section(title: String, roles: [Role], onTapRole: @escaping (Role?) -> Void) -> some View {
		VStack(alignment: .leading, spacing: 0) {
			StyledText(title, font: UIFont.appFont(size: 13))
				.padding(.leading, 7)
				.padding(.bottom, 7)

			ForEach(roles, id: \.self) { role in
				ItemButton(
					leadingText: role.displayName,
					trailingText: "\(role.memberCount ?? 0) Members", trailingIcon: R.image.rightArrow.image,
					onTap: { onTapRole(role) }
				)
			}
			.padding(.top, 6)
			.padding(.bottom, 6)
		}
		.padding(.horizontal, 12)
		.padding(.bottom, 28)
	}
}

struct AdminRolesView_Previews: PreviewProvider {
	static var previews: some View {
		AdminRolesView(onTapRole: { _ in })
	}
}
