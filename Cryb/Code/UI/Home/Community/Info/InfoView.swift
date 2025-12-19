//
//  InfoView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 14/03/2022.
//

import SwiftUI

struct InfoView: View {
	@StateObject var viewModel: InfoViewModel

	init(communityStore: CommunityStore) {
		_viewModel = StateObject(wrappedValue: InfoViewModel(communityStore: communityStore))
	}

	var body: some View {
		InfoContentView(state: viewModel.state, infoList: viewModel.infoPages, didTapInfoItem: { info in
			viewModel.getInfoDetails(info: info)
		}, refresh: { viewModel.refreshInfoPages() })
			.onAppear {
				viewModel.refreshInfoPages()
			}
			.fullScreenCover(isPresented: $viewModel.showInfoPage) {
				if let community = viewModel.community,
				   let info = viewModel.selectedInfo {
					CommunityInfoPage(community: community, info: info, showAdminSettings: $viewModel.showInfoPage)
				} else {
					EmptyView()
						.onAppear { viewModel.showInfoPage = false }
				}
			}
	}
}

struct InfoContentView: View {
	let state: InfoViewModel.State
	let infoList: [Info]
	let didTapInfoItem: (Info) -> Void
	let refresh: () -> Void

	private let columns = [
		GridItem(.flexible(), spacing: 11),
		GridItem(.flexible())
	]

	var body: some View {
		ScrollView {
			RefreshControl(coordinateSpace: .named("RefreshControl")) {
				refresh()
			}
			.padding(.top, 30)
			VStack(alignment: .leading, spacing: 40) {
				section(name: "All Documents", infos: infoList)

				if infoList.isEmpty {
					Spacer()
					Text("No Info yet")
					Spacer()
				}
			}
		}.coordinateSpace(name: "RefreshControl")
			.redacted(reason: (state == .info) ? .init() : .placeholder)
	}

	@ViewBuilder private func section(name: String, infos: [Info]) -> some View {
		if !infos.isEmpty {
			VStack(alignment: .leading) {
				StyledText(
					name,
					font: UIFont.appFont(weight: .bold)
				)

				LazyVGrid(columns: columns, spacing: 3) {
					ForEach(infos) { item in
						Button(action: {
							didTapInfoItem(item)
						}, label: {
							InfoGridItemView(title: item.title, color: Color(hex: item.color), isNew: item.isNew)
						})
						.disabled(!(state == .info))
					}
				}
				Spacer()
			}
			.padding(.horizontal, 18)
		}
	}
}

struct InfoContentView_Previews: PreviewProvider {
	static var previews: some View {
		InfoContentView(
			state: .info,
			infoList: CommunityPreviewData.infoList,
			didTapInfoItem: { _ in }, refresh: {}
		)

		InfoContentView(
			state: .loading,
			infoList: CommunityPreviewData.infoList,
			didTapInfoItem: { _ in }, refresh: {}
		)
	}
}
