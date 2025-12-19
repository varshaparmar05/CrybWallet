//
//  InviteView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 25/02/2022.
//

import SwiftUI

struct CommunityPageView: View {
	@Environment(\.presentationMode) private var presentationMode

	@StateObject private var viewModel: CommunityPageViewModel
	private let onJoin: () -> Void

	init(communityStore: CommunityStore, communityId: String, onJoin: @escaping () -> Void) {
		_viewModel = StateObject(wrappedValue: CommunityPageViewModel(communityStore: communityStore, communityId: communityId))
		self.onJoin = onJoin
	}

	var body: some View {
		VStack {
			switch viewModel.state {
			case let .introduction(community):
				CommunityPageBaseView(
					community: community,
					pageType: .basic,
					onTapClose: close,
					onNext: {
						viewModel.state = .guidelines(community)
					}
				)
			case let .guidelines(community):
				CommunityGuidelinesView(
					community: community,
					onTapClose: close,
					onTapContinue: {
						viewModel.state = .join(community)
					}
				)
			case let .join(community):
				CommunityPageBaseView(
					community: community,
					pageType: .join { viewModel.state = .guidelines(community) },
					onTapClose: close,
					onNext: {
						viewModel.joinCommunity {
							onJoin()
							close()
						}
					}
				)
			case .loading: ProgressView()
			}
		}.overlay(
			ZStack {
				Color.black.opacity(0.5)
				ActivityIndicator(color: .white)
			}
			.ignoresSafeArea()
			.opacity(viewModel.isJoining ? 1 : 0)
		)
	}

	private func close() {
		presentationMode.wrappedValue.dismiss()
	}
}
