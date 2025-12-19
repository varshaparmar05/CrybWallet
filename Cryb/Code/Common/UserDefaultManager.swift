//
//  UserManager.swift
//  Cryb
//
//  Created by Yagnik Suthar on 17/02/22.
//

import Foundation

private enum AppConstants {
	// NSUserDefaults persistence keys
	static let isUserLogin = "isUserLogin"
	static let accessToken = "accessToken"
	static let chatServiceToken = "chatServiceToken"
    static let groupID = "GroupID"
    static let userID = "UserID"
    static let isMenuOpened = "isMenuOpened"
}

final class UserDefaultManager {
    static let shared = UserDefaultManager()
	// user authentication always begins with a UUID
	private let userDefaults = UserDefaults.standard

	var isUserLogin: Bool {
		get {
			return userDefaults.object(forKey: AppConstants.isUserLogin) as? Bool ?? false
		}

		set(newValue) {
			userDefaults.set(newValue, forKey: AppConstants.isUserLogin)
			userDefaults.synchronize()
		}
	}

	// user token data
	var accessToken: String {
		get {
			return userDefaults.object(forKey: AppConstants.accessToken) as? String ?? ""
		}

		set(newValue) {
			userDefaults.set(newValue, forKey: AppConstants.accessToken)
			userDefaults.synchronize()
		}
	}

	var chatServiceToken: String? {
		get {
			return userDefaults.object(forKey: AppConstants.chatServiceToken) as? String
		}

		set(newValue) {
			userDefaults.set(newValue, forKey: AppConstants.chatServiceToken)
			userDefaults.synchronize()
		}
	}
    
    
    var groupID: String {
        get {
            return userDefaults.object(forKey: AppConstants.groupID) as? String ?? ""
        }

        set(newValue) {
            userDefaults.set(newValue, forKey: AppConstants.groupID)
            userDefaults.synchronize()
        }
    }
    
    var userID: String {
        get {
            return userDefaults.object(forKey: AppConstants.userID) as? String ?? ""
        }

        set(newValue) {
            userDefaults.set(newValue, forKey: AppConstants.userID)
            userDefaults.synchronize()
        }
    }
    
    var isMenuOpened: Bool {
        get {
            return userDefaults.object(forKey: AppConstants.isMenuOpened) as? Bool ?? false
        }
        
        set(newValue) {
            userDefaults.set(newValue, forKey: AppConstants.isMenuOpened)
            userDefaults.synchronize()
        }
    }
    
    func saveRecipientsAddress(_ addresses: [RecentSearchAddress]) {
        let data = addresses.map { try? JSONEncoder().encode($0) }
        UserDefaults.standard.set(data, forKey: "recipientsRecentSearchAddress")
    }
    
    func saveRecipientsNFTAddress(_ addresses: [RecentNFTAddress]) {
        let data = addresses.map { try? JSONEncoder().encode($0) }
        UserDefaults.standard.set(data, forKey: "recipientsRecentSearchNFTAddress")
    }

    func getRecipientsAddress() -> [RecentSearchAddress] {
        guard let encodedData = UserDefaults.standard.array(forKey: "recipientsRecentSearchAddress") as? [Data] else {
            return []
        }

        return encodedData.map { try! JSONDecoder().decode(RecentSearchAddress.self, from: $0) }
    }
  
    func getRecipientsNFTAddress() -> [RecentNFTAddress] {
        guard let encodedData = UserDefaults.standard.array(forKey: "recipientsRecentSearchNFTAddress") as? [Data] else {
            return []
        }

        return encodedData.map { try! JSONDecoder().decode(RecentNFTAddress.self, from: $0) }
    }
    
    var defaultCurrency: CurrencyItem? {
        get {
            if let currencyEncodedData = UserDefaults.standard.object(forKey: "defaultCurrency") as? Data {
                let decoder = JSONDecoder()
                if let currencyData = try? decoder.decode(CurrencyItem.self, from: currencyEncodedData){
                    return currencyData
                }
            }
            return nil
        }

        set {
            let encoder = JSONEncoder()
            if let encoded = try? encoder.encode(newValue) {
                UserDefaults.standard.set(encoded, forKey: "defaultCurrency")
                UserDefaults.standard.synchronize()
            }
        }
    }
}

extension UserDefaultManager {
	// MARK: clearAllData

	func clearAllData() {
		let dictionary = userDefaults.dictionaryRepresentation()
		dictionary.keys.forEach { key in
			userDefaults.removeObject(forKey: key)
		}
		userDefaults.synchronize()
	}
}
