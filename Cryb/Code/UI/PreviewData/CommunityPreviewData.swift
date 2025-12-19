//
//  CommunityPreviewData.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 24/02/2022.
//

import Foundation

struct CommunityPreviewData {
	static var html = "<!DOCTYPE html PUBLIC \"-//W3C//DTD HTML 4.01//EN\" \"http://www.w3.org/TR/html4/strict.dtd\">\n<html>\n<head>\n<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">\n<meta http-equiv=\"Content-Style-Type\" content=\"text/css\">\n<title></title>\n<meta name=\"Generator\" content=\"Cocoa HTML Writer\">\n<style type=\"text/css\">\np.p1 {margin: 0.0px 0.0px 0.0px 0.0px; font: 12.0px Helvetica; color: #000000; -webkit-text-stroke: #000000}\np.p2 {margin: 0.0px 0.0px 0.0px 0.0px; font: 12.0px Helvetica; color: #000000; -webkit-text-stroke: #000000; min-height: 13.8px}\nspan.s1 {font-family: 'Helvetica'; font-weight: bold; font-style: normal; font-size: 12.00px; font-kerning: none}\nspan.s2 {font-family: 'Helvetica'; font-weight: normal; font-style: normal; font-size: 12.00px; font-kerning: none}\nspan.s3 {font-family: 'Helvetica'; font-weight: normal; font-style: normal; font-size: 12.00px; text-decoration: underline ; font-kerning: none}\n</style>\n</head>\n<body>\n<p class=\"p1\"><span class=\"s1\">Bitcoin, the original crypto coin</span></p>\n<p class=\"p1\"><span class=\"s2\"><br>\n</span></p>\n<p class=\"p1\"><span class=\"s2\">no </span><span class=\"s1\">guideline</span></p>\n<p class=\"p1\"><span class=\"s2\"><br>\n</span></p>\n<p class=\"p1\"><span class=\"s3\">Do whatever you want</span></p>\n<p class=\"p1\"><span class=\"s2\"><br>\n</span></p>\n<p class=\"p1\"><span class=\"s2\">Don&#x2019;t forget to invest!</span></p>\n<p class=\"p2\"><span class=\"s2\"></span><br></p>\n<p class=\"p2\"><span class=\"s2\"></span><br></p>\n<p class=\"p1\"><span class=\"s2\">Added a </span><span class=\"s3\">line</span></p>\n</body>\n</html>"

	static let asset = Asset(id: "8wg", image: CrybImage(small: "https://cryb-dev-media.s3.amazonaws.com/__sized__/commons/asset/nB94uJRETNiVO_VgvZFn0Q-thumbnail-150x150.png", original: "https://cryb-dev-media.s3.amazonaws.com/commons/asset/nB94uJRETNiVO_VgvZFn0Q.png", medium: "https://cryb-dev-media.s3.amazonaws.com/__sized__/commons/asset/nB94uJRETNiVO_VgvZFn0Q-thumbnail-600x600.png", fullSize: "https://cryb-dev-media.s3.amazonaws.com/__sized__/commons/asset/nB94uJRETNiVO_VgvZFn0Q-thumbnail-1080x1080.png"), orientation: "", dimensions: Dimensions(height: 0, width: 0))

	static let communityWithColor = Community(
		id: "1338b119-f389-4c43-8feb-873f61f7bfaa",
		coin: Coin(
			id: "8fsea",
			name: "XRP",
			symbol: "A",
			logo: asset
		),
		cardColour: "##F7931A",
		membersCount: 10,
		description: "A brief description about this community and why it exists.",
		guidelines: html,
		membersAvatar: []
	)

	static let communityWithoutColor = Community(
		id: "bcbdd605-9ab0-4620-ba00-f88e636fbb9a",
		coin: Coin(
			id: "8fsea",
			name: "Bitcoin",
			symbol: "Btc",
			logo: asset
		),
		cardColour: nil,
		membersCount: 10,
		description: "A brief description about this community and why it exists.",
		guidelines: html,
		membersAvatar: []
	)

	static let communityJoined = Community(
		id: "bcbdd605-9ab0-4620-ba00-f88e636fbb9a",
		coin: Coin(
			id: "8fsea",
			name: "Bitcoin",
			symbol: "Btc",
			logo: asset
		),
		cardColour: nil,
		membersCount: 10,
		description: "A brief description about this community and why it exists.",
		guidelines: html,
		membersAvatar: []
	)

	static let communityList = [communityWithColor, communityWithoutColor, communityJoined]

	static let userCommunity = UserCommunity(member: member1, community: communityWithColor)

	static let infoText = "<!DOCTYPE html PUBLIC \"-//W3C//DTD HTML 4.01//EN\" \"http://www.w3.org/TR/html4/strict.dtd\">\n<html>\n<head>\n<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">\n<meta http-equiv=\"Content-Style-Type\" content=\"text/css\">\n<title></title>\n<meta name=\"Generator\" content=\"Cocoa HTML Writer\">\n<style type=\"text/css\">\np.p1 {margin: 0.0px 0.0px 0.0px 0.0px; font: 12.0px Helvetica; color: #000000; -webkit-text-stroke: #000000}\np.p2 {margin: 0.0px 0.0px 0.0px 0.0px; font: 12.0px Helvetica; color: #000000; -webkit-text-stroke: #000000; min-height: 13.8px}\nspan.s1 {font-family: 'Helvetica'; font-weight: bold; font-style: normal; font-size: 12.00px; font-kerning: none}\nspan.s2 {font-family: 'Helvetica'; font-weight: normal; font-style: normal; font-size: 12.00px; font-kerning: none}\nspan.s3 {font-family: 'Helvetica'; font-weight: normal; font-style: normal; font-size: 12.00px; text-decoration: underline ; font-kerning: none}\n</style>\n</head>\n<body>\n<p class=\"p1\"><span class=\"s1\">Bitcoin, the original crypto coin</span></p>\n<p class=\"p1\"><span class=\"s2\"><br>\n</span></p>\n<p class=\"p1\"><span class=\"s2\">no </span><span class=\"s1\">guideline</span></p>\n<p class=\"p1\"><span class=\"s2\"><br>\n</span></p>\n<p class=\"p1\"><span class=\"s3\">Do whatever you want</span></p>\n<p class=\"p1\"><span class=\"s2\"><br>\n</span></p>\n<p class=\"p1\"><span class=\"s2\">Don&#x2019;t forget to invest!</span></p>\n<p class=\"p2\"><span class=\"s2\"></span><br></p>\n<p class=\"p2\"><span class=\"s2\"></span><br></p>\n<p class=\"p1\"><span class=\"s2\">Added a </span><span class=\"s3\">line</span></p>\n</body>\n</html>"

	static let info1: Info = .init(id: "1", title: "🔑 Keys", body: infoText, creationDate: nil, lastUpdate: nil, color: "#00A7FF", isNew: false, creator: nil)
	static let info2: Info = .init(id: "2", title: "💻 Website", body: infoText, creationDate: nil, lastUpdate: nil, color: "#7039F5", isNew: false, creator: nil)
	static let info3: Info = .init(id: "3", title: "📱 Social Media", body: infoText, creationDate: nil, lastUpdate: nil, color: "#5675EB", isNew: true, creator: nil)
	static let info4: Info = .init(id: "4", title: "💰 Tokenomics", body: infoText, creationDate: nil, lastUpdate: nil, color: "#5675EB", isNew: false, creator: nil)
	static let info5: Info = .init(id: "5", title: "🤓 Newbies", body: infoText, creationDate: nil, lastUpdate: nil, color: "#DD708F", isNew: false, creator: nil)

	static let infoList = [info1, info2, info3, info4, info5]

	static let adminRole = Role(identifier: "7r68ifyg", displayName: "Admin", memberCount: 3)
	static let developerRole = Role(identifier: "7raf68ifyg", displayName: "Developer", memberCount: 10)
	static let managerRole = Role(identifier: "7r68wtifyg", displayName: "Manager", memberCount: 12)
	static let analystRole = Role(identifier: "b8tcnower", displayName: "Analyst", memberCount: 31048)

	static let roleList = [developerRole, managerRole, analystRole]

	static let member1 = CommunityMember(id: "789g26oyh", roles: roleList, communityId: "fiso8", isAdmin: true, joiningDate: Date(), leftDate: nil, blockedDate: Date(), user: user)

	static let member2 = CommunityMember(id: "aevwoto8t", roles: roleList, communityId: "wcy", isAdmin: false, joiningDate: Date(), leftDate: Date(), blockedDate: nil, user: user)

	static let member3 = CommunityMember(id: "w5d6efg", roles: roleList, communityId: "yftgu", isAdmin: false, joiningDate: Date(), leftDate: Date(), blockedDate: Date(), user: user)

	static let memberList = [member1, member2, member3]

	static let user = User(id: "fuiygohpj[k", firstName: "Ben", lastName: "Marlisf", email: "ben.marlsia@asf.asf", token: "fuyighojpkhgfud", chatServiceToken: "fuyighoajsdhg", avatar: nil, username: "Benef")
}
