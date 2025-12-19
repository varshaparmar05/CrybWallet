//
//  SendItemModel.swift
//  Wallet
//
//  Created by kaushal panchal on 05/04/22.
//

import Foundation
struct SendItemModel: Codable {
    var message : String?
    var result : responseData?
    var success : Bool?
}

struct responseData: Codable {
    var balances : [TokenItem]?
}
struct BalanceItem : Codable {
    var balance : Float?
    var imageId : Int?
    var network : String?
    var token : String?
    var tokenApiId : String?
}
