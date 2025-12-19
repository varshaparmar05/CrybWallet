//
//  CommunityRepository.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 23/02/2022.
//

import Combine

protocol CommunityRepository {
	func fetchCommunities() -> AnyPaginator<Community>
	func fetchCommunity(id: String) -> AnyPublisher<Community, Error>
	func fetchUserCommunityMemberships() -> AnyPublisher<[UserCommunity], Error>
	func joinCommunity(id: String) -> AnyPublisher<CommunityMember, Error>
	func leaveCommunity(id: String) -> AnyPublisher<Void, Error>

	func fetchCommunityMembers(id: String) -> AnyPublisher<[CommunityMember], Error>

	func updateCommunityGuidelines(for id: String, guidelines: String) -> AnyPublisher<String, UpdateGuidelinesError>
	func blockCommunityMembers(communityId: String, memberId: String) -> AnyPublisher<CommunityMember, Error>

	func getKeyInfoPage(communityId: String) -> AnyPublisher<[Info], Error>
	func createKeyInfoPage(communityId: String, title: String, body: String) -> AnyPublisher<Info, Error>
	func updateKeyInfoPage(communityId: String, infoId: String, title: String, body: String) -> AnyPublisher<Info, Error>
	func fetchKeyInfoPageDetails(communityId: String, infoId: String) -> AnyPublisher<Info, Error>
	func deleteKeyInfoPage(communityId: String, infoId: String) -> AnyPublisher<Void, Error>
}
