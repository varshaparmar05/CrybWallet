//
//  MnemonicModel.swift
//  Reltime
//
//  Created by Abhijith on 21/03/22.
//

import Foundation

struct MnemonicRequest: Codable {
    var wallets: [Walletobj]
    var user_reference_id: String
}




// MARK: - Welcome
struct MnemonicResponse: Codable {
    let success: Bool
    let message: String
    let result: MnemoicResult
    enum CodingKeys: String, CodingKey {
        case success = "success"
        case message = "message"
        case result = "result"
      
    }
}

// MARK: - Result
struct MnemoicResult: Codable {
    let multiCoinWalletGroupID: String
    enum CodingKeys: String, CodingKey {
        case multiCoinWalletGroupID = "multi_coin_wallet_group_id"
      
      
    }
}

struct UserOBJ: Codable {
    let walletId, userReferenceId,userId: String?
   
    enum CodingKeys: String, CodingKey {
        case walletId = "contact_number"
        case userReferenceId = "joined_date"
        case userId = "userId"
      
    }
}



struct Walletobj: Codable {
    let walletId, wallet_network: String?
   
    enum CodingKeys: String, CodingKey {
        case walletId = "wallet_id"
        case wallet_network = "wallet_network"
    }
}

