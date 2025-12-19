//
//  CommunityStore.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 01/03/2022.
//

import Combine
import Foundation

final class CommunityStore: ObservableObject {
	@Published var communities: [Community] = []
	@Published var userCommunities: [UserCommunity] = []
	@Published var selectedCommunity: UserCommunity?

	private let repository: CommunityRepository
	private var cancellables: Set<AnyCancellable> = .init()

	init(communityRepository: CommunityRepository) {
		repository = communityRepository
		refreshCommunities()
	}

	func refreshCommunities(onError: (() -> Void)? = nil) {
		let paginator = repository.fetchCommunities()

		paginator.objects
			.assign(to: &$communities)

		paginator.fetchNextPage()
			.onError { error in
				print(error.localizedDescription)
				onError?()
			}
			.sink()
			.store(in: &cancellables)
	}

	func getCommunity(id: String, onError: ((Error) -> Void)? = nil, onSuccess: ((Community) -> Void)? = nil) {
		repository.fetchCommunity(id: id)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { [weak self] community in
				if let communities = self?.communities {
					self?.communities = communities.map { $0.id == community.id ? community : $0 }
				}
				if self?.selectedCommunity?.community.id == id {
					self?.selectedCommunity?.community = community
				}
				onSuccess?(community)
			}
			.store(in: &cancellables)
	}

	func refreshUserCommunities(onError: ((Error) -> Void)? = nil, onSuccess: (([UserCommunity]) -> Void)? = nil) {
		repository.fetchUserCommunityMemberships()
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { [weak self] userCommunities in
				self?.userCommunities = userCommunities
				if let userCommunity = userCommunities.first {
					self?.selectedCommunity = userCommunity
				}
				onSuccess?(userCommunities)
			}
			.store(in: &cancellables)
	}

	func joinCommunity(_ community: Community, onSuccess: (() -> Void)? = nil) {
		repository.joinCommunity(id: community.id)
			.onSuccessComplete { [weak self] _ in
				self?.refreshUserCommunities(onSuccess: { _ in
					self?.refreshCommunities()
					onSuccess?()
				})
			}
			.store(in: &cancellables)
	}

	func leaveCommunity(_ community: Community, onSuccess: (() -> Void)? = nil) {
		repository.leaveCommunity(id: community.id)
			.onSuccessComplete { [weak self] _ in
				if let index = self?.userCommunities.firstIndex(where: { $0.community.id == community.id }) {
					self?.userCommunities.remove(at: index)
				}
				if self?.selectedCommunity?.community.id == community.id {
					self?.selectedCommunity = self?.userCommunities.first
				}
				self?.refreshCommunities()
				onSuccess?()
			}
			.store(in: &cancellables)
	}

	func getCommunityMembers(_ id: String, onError: ((Error) -> Void)? = nil, onSuccess: (([CommunityMember]) -> Void)? = nil) {
		repository.fetchCommunityMembers(id: id)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { members in
				onSuccess?(members)
			}
			.store(in: &cancellables)
	}

	func blockCommunityMembers(communityId: String, memberId: String, onSuccess: (() -> Void)? = nil) {
		repository.blockCommunityMembers(communityId: communityId, memberId: memberId)
			.onError { error in
				print(error.localizedDescription)
			}
			.onSuccessComplete { _ in
				Logger.debug("User blocked")
				onSuccess?()
			}
			.store(in: &cancellables)
	}

	func updateCommunityGuidelines(id: String, guidelines: String, onSuccess: (() -> Void)? = nil) {
		repository.updateCommunityGuidelines(for: id, guidelines: guidelines)
			.onError {
				Logger.error("\($0)")
			}
			.onSuccessComplete { [weak self] newGuidelines in
				if let index = self?.communities.firstIndex(where: { $0.id == id }) {
					self?.communities[index].guidelines = newGuidelines
				}
				if self?.selectedCommunity?.community.id == id {
					self?.selectedCommunity?.community.guidelines = newGuidelines
				}
				onSuccess?()
			}
			.store(in: &cancellables)
	}

	func updateSelectedCommunity(community: UserCommunity) {
		selectedCommunity = userCommunities.first { $0.community.id == community.community.id }
		Tracker.shared.logOpenCommunity(community: community.community)
	}

	func getKeyInfoPages(communityId: String, onError: ((Error) -> Void)? = nil, onSuccess: (([Info]) -> Void)? = nil) {
		repository.getKeyInfoPage(communityId: communityId)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { info in
				onSuccess?(info)
			}
			.store(in: &cancellables)
	}

	func createKeyInfoPage(communityId: String, title: String, body: String, onError: ((Error) -> Void)? = nil, onSuccess: ((Info) -> Void)? = nil) {
		repository.createKeyInfoPage(communityId: communityId, title: title, body: body)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { info in
				onSuccess?(info)
			}
			.store(in: &cancellables)
	}

	func updateKeyInfoPage(communityId: String, infoId: String, title: String, body: String, onError: ((Error) -> Void)? = nil, onSuccess: ((Info) -> Void)? = nil) {
		repository.updateKeyInfoPage(communityId: communityId, infoId: infoId, title: title, body: body)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { info in
				onSuccess?(info)
			}
			.store(in: &cancellables)
	}

	func getKeyInfoPageDetails(communityId: String, infoId: String, onError: ((Error) -> Void)? = nil, onSuccess: ((Info) -> Void)? = nil) {
		repository.fetchKeyInfoPageDetails(communityId: communityId, infoId: infoId)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { info in
				onSuccess?(info)
			}
			.store(in: &cancellables)
	}

	func deleteKeyInfoPage(communityId: String, infoId: String, onError: ((Error) -> Void)? = nil, onSuccess: (() -> Void)? = nil) {
		repository.deleteKeyInfoPage(communityId: communityId, infoId: infoId)
			.onError { error in
				onError?(error)
			}
			.onSuccessComplete { _ in
				onSuccess?()
			}
			.store(in: &cancellables)
	}

	func reset() {
		communities = []
		userCommunities = []
		selectedCommunity = nil
	}
}
