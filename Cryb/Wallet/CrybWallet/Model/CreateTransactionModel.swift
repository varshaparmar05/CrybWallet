//
//  CreateTransactionModel.swift
//  Wallet
//
//  Created by kaushal panchal on 06/04/22.
//

import Foundation
struct CreateTransactionModel: Codable {
    var message : String?
    var result : CreateTransactionData?
    var success : Bool?
}

struct CreateTransactionBTCModel: Codable {
    var message : String?
    var result : CreateTransactionBTCData?
    var success : Bool?
}
struct CreateTransactionData: Codable {
    var txnBuild : TxnBuildItem?
    var chainName :  String?
    var chainId :  String?
}
struct CreateTransactionBTCData: Codable {
    var txnBuild : BTCTxnBuildItem?
    var chainName :  String?
    var chainId :  String?
}
struct TxnBuildItem : Codable {
    var data : String?
    var gasLimit : String?
    var gasPrice : String?
     var nonce : String?
     var to : String?
     var from : String?
     var amount : UInt64?
     var recentBlockhash : String?
     var value : String?
     var programId : String?
}
struct BTCTxnBuildItem : Codable {
    var data : String?
    var gasLimit : String?
    var gasPrice : String?
     var nonce : String?
     var to : String?
     var from : String?
     var amount : Int?
     var recentBlockhash : String?
     var programId : String?
    let tx_hash: String?
    let blockHeight, tx_input_n, tx_output_n, value: Int?
    let script: String?
}
//For buy  transaction----------------------------------------------
struct TransactionResponse : Codable{
    let success: Bool?
    let message: String?
    let result: TransactionResult?
}

// MARK: - Result
struct TransactionResult: Codable {
    let txns: Txns
}

// MARK: - Txns
struct Txns : Codable{
    let count: Int?
    let rows: [Row]?
    let singlerows: Row?
}

// MARK: - Row
struct Row : Codable{
    let transactionId, userWalletGroupId, transactionType: String?
    let amount: Double?
    let transactionHash, transactionStatus, coinName, coinSymbol: String?
    let  fromWallet, toWallet: String?
    let txnReceipt: TxnReceipt?
    var datas: Datas?
    let transactionNetwork, tokenContractAddress, createdAt, updatedAt: String?
   // let userID: NSNull?
}

// MARK: - TxnReceipt
struct TxnReceipt : Codable{
    let nonce: Int?
    let eventID, createdAt: String?
    let webhookData: WebhookData?
    let networkFee: Double?
    
}

// MARK: - WebhookData
struct WebhookData : Codable{
    let id, status, userID, network: String?
    let createdAt, updatedAt: String?
    let amountPaid, fiatAmount: Int?
  //  let walletLink: String?
    let completedAt, isBuyOrSell: String?
    let cryptoAmount: Double
    let fiatCurrency, statusReason, walletAddress, cryptoCurrency: String?
    let totalFeeInFiat: Double?
   // let cardPaymentData: CardPaymentData?
    let conversionPrice, fiatAmountInUsd: Double?
    let paymentOptionID: String?
   // let statusHistories: [StatusHistory]?
    let transactionHash: String?
//    let transactionLink: String?
    let internalOrderStatus: String?
    let addressAdditionalData: Bool?
    let partnerFeeInLocalCurrency: Double?
}

//MARK:-Transaction Detail Response-----------------------------



// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let welcome = try? newJSONDecoder().decode(Welcome.self, from: jsonData)

import Foundation

// MARK: - Welcome
struct TransactionDetailResponse: Codable{
    let success: Bool?
    let message: String?
    let result: DetailResult?
}

// MARK: - Result
struct DetailResult : Codable{
    let txn: Txn?
}
//struct Txn : Codable{
//    var transactionId, userWalletGroupID, transactionType: String?
//    var amount: Double?
//    var transactionHash, transactionStatus, coinName, coinSymbol: String?
//    var fromWallet, toWallet: String?
//    var txnReceipt: TxnReceipt?
//    var transactionNetwork, tokenContractAddress: String?
//    var webhookID: String?
//    var tokenApiId: String?
//    var datas: Datas?
//    var createdAt, updatedAt, exchangeRateID: String?
//    var userID: String?
//    let imageId: Int?
//    var  tokenDecimal: String?
//    var explorerURL: String?
//}
// MARK: - Txn
struct Txn : Codable{
    let transactionId, userWalletGroupID, transactionType,tokenApiId: String?
    let amount: Double?
    let transactionHash, transactionStatus, coinName, coinSymbol: String?
    let exchangeRateID, fromWallet, toWallet: String?
    var txnReceipt: TxnReceipt?
    var datas: Datas?
    let transactionNetwork,explorerUrl: String?
   // let tokenContractAddress: NSNull
    let createdAt, updatedAt : String?
    let imageId: Int?
   // let userID: NSNull
}

// MARK: - TxnReceipt
struct TxnReceiptData : Codable{
    let r, s, v, to: String?
    let gas: Int?
    let from, hash: String?
    let type: Int?
    let input: String?
    let nonce: Int?
    let value, gasPrice, blockHash: String?
    let blockNumber, transactionIndex: Int?
}

struct Datas: Codable {
    var name, amount, symbol, metadata: String?
    var ownerOf, tokenID: String?
    var tokenURI: String?
    var tokenHash, blockNumber, contractType, tokenAddress: String?
    var lastMetadataSync, blockNumberMinted, lastTokenURISync: String?
}

