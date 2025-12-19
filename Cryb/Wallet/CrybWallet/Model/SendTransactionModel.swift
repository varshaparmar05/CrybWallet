//
//  SendTransactionModel.swift
//  Wallet
//
//  Created by kaushal panchal on 07/04/22.
//

import Foundation
struct SendTransactionModel: Codable {
    var message : String?
    var result : SendTransactionResultData?
    var success : Bool?
}
struct SendTransactionResultData: Codable {
    let txnHash: String?
    let transactionId: String?
}
