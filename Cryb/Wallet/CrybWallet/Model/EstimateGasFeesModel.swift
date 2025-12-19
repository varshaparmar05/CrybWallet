//
//  EstimateGasFeesModel.swift
//  Wallet
//
//  Created by kaushal panchal on 07/04/22.
//

import Foundation
struct EstimateGasFeesModel: Codable {
    var message : String?
    var result : EstimateGasFeesData?
    var success : Bool?
}
struct EstimateGasFeesData: Codable {
    var gasFee,gasFeeInToken,maxGasFee,maxGasFeeInToken,gasToken : String?
    var gasLimit : Int?
}
