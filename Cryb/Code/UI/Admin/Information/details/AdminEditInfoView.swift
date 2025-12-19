//
//  EditInfoView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 09/03/2022.
//

import AuthenticationServices
import SwiftUI

struct AdminEditInfoView: View {
	@Environment(\.presentationMode) private var presentationMode
	@StateObject private var viewModel: AdminEditInfoViewModel

	init(info: Info?, community: Community, communityStore: CommunityStore) {
		_viewModel = StateObject(wrappedValue: AdminEditInfoViewModel(info: info, community: community, communityStore: communityStore))
	}

	var body: some View {
		EditInfoContentView(
			state: viewModel.state,
			info: viewModel.info,
			title: $viewModel.title,
			content: $viewModel.textManager.nsString,
			range: $viewModel.textManager.range,
			changeStyle: viewModel.changeStyle,
			saveInfo: {
				viewModel.saveInfo {
					presentationMode.wrappedValue.dismiss()
				}
			}, onTapArchive: {
				viewModel.deleteInfo {
					presentationMode.wrappedValue.dismiss()
				}
			}
		)
	}
}

struct EditInfoContentView: View {
	@State private var showArchiveConfirmDialog: Bool = false
	@State private var showStyleView: Bool = false

	let state: AdminEditInfoViewModel.State
	let info: Info?
	@Binding var title: String
	@Binding var content: NSAttributedString
	@Binding var range: NSRange
	let changeStyle: (TextStyleType) -> Void
	let saveInfo: () -> Void
	let onTapArchive: () -> Void

	var body: some View {
		VStack {
			HeaderTextField(text: $title, placeholder: "Type a Custom Name")
				.padding(.top, 10)
				.if(showArchiveConfirmDialog) {
					$0.padding(.top, safeAreaInsets?.top)
				}

			switch state {
			case .info:
				editInfo
			case .loading:
				loading
			}
		}
		.dialog(isShowing: $showArchiveConfirmDialog, dialogContent: {
			ArchiveDialog(showDialog: $showArchiveConfirmDialog, onConfirm: onTapArchive)
		})
		.navigationBarHidden(true)
		.if(showArchiveConfirmDialog) {
			$0.ignoresSafeArea()
		}
	}

	private var editInfo: some View {
		VStack {
			RichTextEditor(text: $content, range: $range)
			footer
		}
	}

	private var footer: some View {
		ZStack(alignment: .leading) {
			VStack {
				HStack(spacing: 0) {
					Button(action: {
						showStyleView.toggle()
					}, label: {
						R.image.style.image
					})

					LargeCapsuleButton("Save Page", style: .gradient, action: {
						saveInfo()
					})
                    .disabled(content.string.isEmpty)
                    .opacity(content.string.isEmpty ? 0.6 : 1)
					.padding(.leading, 7)
				}

				if info != nil {
					Button(action: { showArchiveConfirmDialog = true }, label: {
						StyledText("Archive Page", font: UIFont.appFont(weight: .bold), color: R.color.errorRed.color)
							.padding(.top, 16)
							.padding(.bottom, 18)
							.if(showArchiveConfirmDialog) {
								$0.padding(.bottom, safeAreaInsets?.bottom)
							}
					})
				}
			}

			if showStyleView {
				TextStyleView(onTapStyle: changeStyle)
					.offset(y: -80)
			}
		}
		.padding(.horizontal, 20)
		.padding(.bottom, 10)
	}

	private var loading: some View {
		VStack {
			Spacer()
			ProgressView()
			Spacer()
		}
	}
}

struct EditInfoView_Previews: PreviewProvider {
	static var previews: some View {
		EditInfoContentView(
			state: .info,
			info: CommunityPreviewData.info1,
			title: .constant("🔑 Keys"),
			content: .constant(NSAttributedString()),
			range: .constant(NSRange()),
			changeStyle: { _ in },
			saveInfo: {}, onTapArchive: {}
		)
		EditInfoContentView(
			state: .loading,
			info: CommunityPreviewData.info1,
			title: .constant("🔑 Keys"),
			content: .constant(NSAttributedString()),
			range: .constant(NSRange()),
			changeStyle: { _ in },
			saveInfo: {}, onTapArchive: {}
		)
	}
}

struct ArchiveDialog: View {
	@Binding var showDialog: Bool
	let onConfirm: () -> Void

	var body: some View {
		VStack(spacing: 0) {
			HStack {
				Spacer()
				Button(action: close, label: {
					R.image.closeDark.image
				})
				.padding(.top, 11)
				.padding(.trailing, 10)
			}

			VStack(spacing: 0) {
				StyledText("Are you sure you want to archive?", font: .appFont(size: 16, weight: .bold))
					.multilineTextAlignment(.center)
					.padding(.top, 4)

				StyledText("You can recover from the “Archived” Section.")
					.multilineTextAlignment(.center)
					.padding(.top, 8)

				LargeCapsuleButton("Archive", style: .gradient, action: {
					onConfirm()
					close()
				})
				.frame(width: 162)
				.padding(.top, 20)

				Button(action: close, label: {
					StyledText("Cancel", font: UIFont.appFont(weight: .bold), color: R.color.errorRed.color)
						.padding(.top, 20)
						.padding(.bottom, 23)
				})
			}.padding(.horizontal, 40)
		}
	}

	private func close() {
		showDialog = false
	}
}

struct ArchiveDialog_Previews: PreviewProvider {
	static var previews: some View {
		ArchiveDialog(showDialog: .constant(true), onConfirm: {})
	}
}
