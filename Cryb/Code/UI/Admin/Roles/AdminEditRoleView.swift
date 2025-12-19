//
//  AdminCreateRoleView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 16/03/2022.
//

import SwiftUI

struct AdminEditRoleView: View {
	@Environment(\.presentationMode) private var presentationMode

	@StateObject var viewModel: AdminEditRoleViewModel

	init(community: Community, role: Role?) {
		_viewModel = StateObject(wrappedValue: AdminEditRoleViewModel(role: role, community: community))
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 0) {
			HeaderTextField(text: $viewModel.title, placeholder: "Type a Role Name")
				.padding(.top, 10)
				.if(viewModel.showArchiveConfirmDialog) {
					$0.padding(.top, safeAreaInsets?.top)
				}

			StyledText("Members", font: UIFont.appFont(size: 13))
				.padding(.leading, 19)
				.padding(.top, 49)
				.padding(.bottom, 16)

			ScrollView {
				ForEach(viewModel.members) { member in
					let isAdded = viewModel.addedMembers.contains(where: { $0.id == member.id })
					ItemView(
						imageUrl: member.user?.avatar?.image?.small,
						text: member.user?.username ?? "",
						icon: isAdded ? R.image.checkmark.image : R.image.add.image,
						enableIconTap: true,
						onTapIcon: {
							if isAdded {
								viewModel.addedMembers.removeAll(where: { $0.id == member.id })
							} else {
								viewModel.addedMembers.append(member)
							}
						}
					)
					.padding(.top, 18)
				}
			}
			Spacer()

			VStack(spacing: 0) {
				LargeCapsuleButton("Save Page", style: .gradient) {
					viewModel.saveRole {
						presentationMode.wrappedValue.dismiss()
					}
				}
				.padding(.horizontal, 18)
				.disabled(viewModel.title.isEmpty)

				if viewModel.role != nil {
					Button(action: { viewModel.showArchiveConfirmDialog = true }, label: {
						StyledText("Archive Page", font: UIFont.appFont(weight: .bold), color: R.color.errorRed.color)
							.padding(.top, 16)
							.padding(.bottom, 18)
							.if(viewModel.showArchiveConfirmDialog) {
								$0.padding(.bottom, safeAreaInsets?.bottom)
							}
					})
				}
			}
		}
		.dialog(isShowing: $viewModel.showArchiveConfirmDialog, dialogContent: {
			ArchiveDialog(showDialog: $viewModel.showArchiveConfirmDialog, onConfirm: {})
		})
		.navigationBarHidden(true)
		.if(viewModel.showArchiveConfirmDialog) {
			$0.ignoresSafeArea()
		}
	}
}

struct AdminCreateRoleView_Previews: PreviewProvider {
	static var previews: some View {
		AdminEditRoleView(community: CommunityPreviewData.communityJoined, role: CommunityPreviewData.adminRole)
	}
}
