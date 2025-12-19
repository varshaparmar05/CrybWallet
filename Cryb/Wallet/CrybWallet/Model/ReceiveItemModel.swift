//
//  ReceiveItemModel.swift
//  Wallet
//
//  Created by kaushal panchal on 05/04/22.
//

import Foundation
struct ReceiveItemModel: Codable {
    var message : String?
    var result : ReceivedResultData?
    var success : Bool?
}

struct ReceivedResultData: Codable {
    var balances : [TokenItem]?
}
struct TokenItem : Codable {
    var address : String?
    var name : String?
    var imageId : Int?
    var network : String?
    var token : String?
    var tokenApiId : String?
    var tokenDecimal : Int?
    var tokenbalance : Float?
    var balance : Float?
    var coin24hrChange : Float?
    var marketValue : Float?
}
