//
//  CrybRestApi+Community.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 23/02/2022.
//

import Combine
import Foundation
import Networking

extension CrybRestApi: CommunityRepository {
	func fetchCommunities() -> AnyPaginator<Community> {
		let paginator = RestApiPaginator<CommunityJson, Community>(
			baseUrl: baseUrl,
			"/communities?page=1&per_page=10",
			client: network,
			mapping: { $0.asModel }
		)
		return AnyPaginator(paginator)
	}

	func fetchCommunity(id: String) -> AnyPublisher<Community, Error> {
		get("/communities/\(id)")
			.map { (json: CommunityJson) in json.asModel }
			.eraseToAnyPublisher()
	}

	func fetchUserCommunityMemberships() -> AnyPublisher<[UserCommunity], Error> {
		get("/communities/my-communities")
			.map { (json: PageJson<UserCommunityJson>) in json.results.map { $0.asModel } }
			.eraseToAnyPublisher()
	}

	func joinCommunity(id: String) -> AnyPublisher<CommunityMember, Error> {
		post("/communities/\(id)/join-community")
			.map { (json: CommunityMemberJson) in json.asModel }
			.eraseToAnyPublisher()
	}

	func leaveCommunity(id: String) -> AnyPublisher<Void, Error> {
		put("/communities/\(id)/leave-community")
			.eraseToAnyPublisher()
	}

	func fetchCommunityMembers(id: String) -> AnyPublisher<[CommunityMember], Error> {
		get("/communities/\(id)/members")
			.map { (page: PageJson<CommunityMemberJson>) in page.results.map { $0.asModel } }
			.eraseToAnyPublisher()
	}

	func updateCommunityGuidelines(for id: String, guidelines: String) -> AnyPublisher<String, UpdateGuidelinesError> {
		patch("/communities/\(id)", params: ["guidelines": guidelines])
			.mapError {
				$0.asUpdateGuidelinesError as UpdateGuidelinesError
			}
			.map { (result: CommunityGuidelinesJson) in result.guidelines }
			.eraseToAnyPublisher()
	}

	func blockCommunityMembers(communityId: String, memberId: String) -> AnyPublisher<CommunityMember, Error> {
		put("/communities/\(communityId)/members/\(memberId)/block-member")
			.map { (result: CommunityMemberJson) in result.asModel }
			.eraseToAnyPublisher()
	}

	func getKeyInfoPage(communityId: String) -> AnyPublisher<[Info], Error> {
		get("/communities/\(communityId)/key-info-pages")
			.map { (result: PageJson<InfoJson>) in result.results.map { $0.asModel } }
			.eraseToAnyPublisher()
	}

	func createKeyInfoPage(communityId: String, title: String, body: String) -> AnyPublisher<Info, Error> {
		post("/communities/\(communityId)/key-info-pages", params: ["title": title, "body": body])
			.map { (result: InfoJson) in result.asModel }
			.eraseToAnyPublisher()
	}

	func updateKeyInfoPage(communityId: String, infoId: String, title: String, body: String) -> AnyPublisher<Info, Error> {
		patch("/communities/\(communityId)/key-info-pages/\(infoId)", params: ["title": title, "body": body])
			.map { (result: InfoJson) in result.asModel }
			.eraseToAnyPublisher()
	}

	func fetchKeyInfoPageDetails(communityId: String, infoId: String) -> AnyPublisher<Info, Error> {
		get("/communities/\(communityId)/key-info-pages/\(infoId)")
			.map { (result: InfoJson) in result.asModel }
			.eraseToAnyPublisher()
	}

	func deleteKeyInfoPage(communityId: String, infoId: String) -> AnyPublisher<Void, Error> {
		delete("/communities/\(communityId)/key-info-pages/\(infoId)")
	}
}

extension CommunityJson: NetworkingJSONDecodable {}
extension UserCommunityJson: NetworkingJSONDecodable {}
extension CommunityMemberJson: NetworkingJSONDecodable {}
extension RoleJson: NetworkingJSONDecodable {}
extension CoinJson: NetworkingJSONDecodable {}
extension CommunityGuidelinesJson: NetworkingJSONDecodable {}
extension InfoJson: NetworkingJSONDecodable {}
