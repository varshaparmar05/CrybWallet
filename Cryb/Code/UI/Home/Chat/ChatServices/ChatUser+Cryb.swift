//
//  ChatUser+Cryb.swift
//  Cryb
//
//  Created by Sacha on 31/03/2022.
//

import Foundation
import StreamChat

extension ChatUser {
	var crybUsername: String {
		guard case let .string(username) = customData?["username"] else {
			return crybFirstname ?? name ?? "unknown"
		}
		return username
	}

	var crybFirstname: String? {
		guard case let .string(firstname) = customData?["first_name"] else {
			return nil
		}
		return firstname
	}

	var crybAvatarUrl: URL? {
		guard case let .string(urlString) = customData?["avatar"] else {
			return nil
		}
		return URL(string: urlString)
	}

	private var customData: [String: RawJSON]? {
		guard let customData = extraData["custom_data"],
		      case let .dictionary(customDataDictionary) = customData else {
			return nil
		}
		return customDataDictionary
	}
}
