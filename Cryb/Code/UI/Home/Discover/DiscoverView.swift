//
//  DiscoverView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 11/02/2022.
//

import SwiftUI

struct DiscoverView: View {
	@StateObject var viewModel: DiscoverViewModel
	private let onJoinCommunity: () -> Void

	init(communityStore: CommunityStore, onJoinCommunity: @escaping () -> Void) {
		_viewModel = StateObject(wrappedValue: DiscoverViewModel(communityStore: communityStore))
		self.onJoinCommunity = onJoinCommunity
	}

	var body: some View {
		DiscoverContentView(
			communities: viewModel.communities,
			onTapJoinCommunity: { community in
				viewModel.onTapJoinCommunity(community: community)
			},
			showError: viewModel.showError,
			retryLoading: viewModel.refreshCommunities
		)
		.fullScreenCover(
			isPresented: $viewModel.showCommunityPage,
			onDismiss: {
				viewModel.selectedCommunity = nil
			},
			content: {
				communityPageView
			}
		)
	}

	private var communityPageView: some View {
		Group {
			if let id = viewModel.selectedCommunity?.id {
				CommunityPageView(
					communityStore: viewModel.communityStore,
					communityId: id,
					onJoin: onJoinCommunity
				)
			}
		}.onAppear {
			if viewModel.selectedCommunity == nil {
				viewModel.selectedCommunity = nil
				viewModel.showCommunityPage = false
			}
		}
	}
}

struct DiscoverContentView: View {
	let communities: [DisplayCommunity]
	let onTapJoinCommunity: (Community) -> Void
	let showError: Bool
	let retryLoading: () -> Void
	private let bottomPadding: CGFloat = 130

	var body: some View {
		VStack {
			if !showError {
				mainContent
			} else {
				emptyContent
			}
		}
		.background(R.color.white.color)
	}

	private var mainContent: some View {
		VStack {
			R.image.discoverIcon.image
				.padding(.top, safeAreaInsets?.top)

			StyledText(
				"Welcome to Discover",
				font: UIFont.appFont(size: 24, weight: .bold),
				style: .gradient
			)
			.padding(.top, 22)

			StyledText("Explore communities on Cryb and join them to get updates and access live chats.")
				.padding(.top, 7)
				.lineLimit(nil)
				.multilineTextAlignment(.center)

			if !communities.isEmpty {
				DiscoverCarousel(communities: communities, onTapJoinCommunity: onTapJoinCommunity)
					.padding(.top, 36)
					.padding(.bottom, 43)
					.transition(.fade)

			} else {
				ProgressView()
					.padding(.top, 150)
				Spacer()
			}
		}
		.padding(.bottom, bottomPadding)
		.padding(.horizontal, 50)
		.background(R.color.white.color.opacity(0.8))
		.transition(.fade)
	}

	private var emptyContent: some View {
		HStack {
			Spacer()
			VStack {
				Spacer()
				HomeErrorResponseView(retry: retryLoading)
				Spacer()
			}
			Spacer()
		}
	}
}

struct DiscoverView_Previews: PreviewProvider {
	static var previews: some View {
		DiscoverContentView(
			communities: CommunityPreviewData.communityList.map { DisplayCommunity(community: $0, isJoined: false) },
			onTapJoinCommunity: { _ in },
			showError: false,
			retryLoading: {}
		)

		DiscoverContentView(
			communities: [],
			onTapJoinCommunity: { _ in },
			showError: false,
			retryLoading: {}
		)

		DiscoverContentView(
			communities: [],
			onTapJoinCommunity: { _ in },
			showError: true,
			retryLoading: {}
		)
	}
}
