///
//  WalletModel.swift
//  Wallet
//
//  Created by Varsha Parmar on 04/04/22.
//

import Foundation

struct PortfolioRequest: Codable {
    var multi_coin_wallet_group_id: String
}

struct WalletResponse: Codable {
    var message : String?
    var result : responseData?
    var success : Bool?
}








struct WalletGroup: Codable {
    let success: Bool
    let message: String
    let result: GroupResult
}

// MARK: - Result
struct GroupResult: Codable {
    let walletGroupId: String?
}
