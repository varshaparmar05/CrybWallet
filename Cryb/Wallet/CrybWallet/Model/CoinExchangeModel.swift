//
//  CoinExchangeModel.swift
//  Wallet
//
//  Created by Varsha Parmar on 07/04/22.
//

import Foundation



struct CoinExchangeModel: Codable {
    let success: Bool?
    let message: String?
    let result: CoinExchangeResult?
}

// MARK: - Result
struct CoinExchangeResult: Codable {
    let rates: [String: [String:Double?]]?
}

// MARK: - Rates
//struct Rates: Codable {
//    let binancecoin, ethereum, tether, polymath: [String: Double]?
//    let pathfundv2 : [String: Double]?
//}

