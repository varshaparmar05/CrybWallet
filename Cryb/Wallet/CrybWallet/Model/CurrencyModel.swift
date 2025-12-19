//
//  CurrencyModel.swift
//  Cryb
//
//  Created by kaushal panchal on 29/06/22.
//
import Foundation
struct CurrencyModel: Codable {
    let success: Bool?
    let message: String?
    let result: CurrencyResult?
}

// MARK: - Result
struct CurrencyResult: Codable {
    var currency = [CurrencyItem]()
}
