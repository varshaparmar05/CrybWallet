//
//  GetUserWalletAddressModel.swift
//  Wallet
//
//  Created by kaushal panchal on 05/04/22.
//

import Foundation
struct GetUserWalletAddressModel: Codable {
    var message : String?
    var result : GetUserWalletAddressData?
    var success : Bool?
}
struct GetUserWalletAddressData: Codable {
    var wallet_address : String?
}
