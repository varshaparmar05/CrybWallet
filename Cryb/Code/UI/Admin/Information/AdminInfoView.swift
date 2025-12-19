//
//  InfoSettingView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 18/02/2022.
//

import SwiftUI

struct AdminInfoView: View {
	@Environment(\.presentationMode) private var presentationMode

	let onTapInfo: (Info?) -> Void

	@StateObject private var viewModel: AdminInfoViewModel

	init(community: Community, communityStore: CommunityStore, onTapInfo: @escaping (Info?) -> Void) {
		_viewModel = StateObject(wrappedValue: AdminInfoViewModel(community: community, communityStore: communityStore)
		)

		self.onTapInfo = onTapInfo
	}

	var body: some View {
		AdminInfoContentView(state: viewModel.state, infoList: viewModel.infoPages, onTapInfo: onTapInfo)
			.onAppear {
				viewModel.getInfoPages()
			}
	}
}

struct AdminInfoContentView: View {
	@Environment(\.presentationMode) private var presentationMode

	let state: AdminInfoViewModel.State
	let infoList: [Info]
	let onTapInfo: (Info?) -> Void

	var body: some View {
		VStack(spacing: 0) {
			StyledText("View and manage key information pages your members can view for your community.", font: UIFont.appFont(size: 13))
				.padding(.top, 15)
				.padding(.horizontal, 20)

			switch state {
			case .info:
				info
			case .loading:
				loading
			}

			LargeCapsuleButton("Add Page", style: .gradient, action: {
				onTapInfo(nil)
			})
			.padding(.horizontal, 12)
			.padding(.top, 29)
		}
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
				StyledText("Key Information", font: UIFont.appFont(size: 16, weight: .bold), color: R.color.lightBlack.color)
			}
		}
	}

	private var info: some View {
		ScrollView {
			ForEach(infoList) { info in
				InfoItemView(text: info.title) {
					onTapInfo(info)
				}
			}
		}
		.padding(.horizontal, 12)
		.padding(.top, 29)
	}

	private var loading: some View {
		VStack {
			Spacer()
			ProgressView()
			Spacer()
		}
	}
}

struct InfoSettingView_Previews: PreviewProvider {
	static var previews: some View {
		AdminInfoContentView(state: .info, infoList: CommunityPreviewData.infoList) { _ in }
		AdminInfoContentView(state: .loading, infoList: CommunityPreviewData.infoList) { _ in }
	}
}

struct InfoItemView: View {
	let text: String
	let action: () -> Void

	var body: some View {
		Button(action: action) {
			HStack(alignment: .center, spacing: 0) {
				StyledText(text, font: UIFont.appFont(size: 14, weight: .bold))
					.padding(.leading, 23)

				Spacer()

				R.image.drag.image
					.padding(.trailing, 20)
			}
			.frame(height: 49)
			.gradientCapsuleBorder
		}
	}
}

struct InfoItemView_Previews: PreviewProvider {
	static var previews: some View {
		InfoItemView(text: "🔑 Keys") {}
	}
}
