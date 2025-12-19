//
//  ApiManager.swift
//  Tribbles_iOS
//
//  Created by kaushal panchal on 10/03/22.
//

import Foundation
import Alamofire
import UIKit
class ApiManager: NSObject {
    
    private override init() { }
    
    static let shared: ApiManager = ApiManager()
    
    let sessionManager = Session.default
    let transakUrl = TransakServerUrl(rawValue: "https://staging-global.transak.com")
    let transakAPIKey = TransakServerAPIKEY(rawValue: "1df2c89b-0e65-4024-b1c2-d03dd4b79035")
    let apiServerPoints = ApiServerPoints(rawValue: "https://api-cryb-dev.devtomaster.com")
    
    enum ApiServerPoints: String {
        case staging = "https://api-cryb-dev.devtomaster.com"
        case UAT = "https://api-cryb-stag.devtomaster.com"
    }
    
    enum TransakServerUrl: String {
        case stagingUrl = "https://staging-global.transak.com"
        case liveUrl = "https://global.transak.com"
        var url: String {
            return TransakServerUrl.stagingUrl.rawValue
        }
    }
    enum TransakServerAPIKEY: String {
        case dev = "1df2c89b-0e65-4024-b1c2-d03dd4b79035"
        case UAT = "00556481-fbdc-40fb-96f3-6e18e67ac28e"
        var apiKey: String {
            return TransakServerAPIKEY.dev.rawValue
        }
    }
    ///
    
    enum ApiEndPoints: String {
        case createWallet = "/user/save-wallet"
        case getGroups = "/user/get-user-multicoin-wallets"
        case getGroupidWithPublicKey = "/user/get-user-multicoin-wallet-by-public-id"
        case getWalletPortfolio = "/user/get-wallet-balance"
        case getplatfomtokens = "/user/get-platfom-tokens"
        case getUserWalletByNetwork = "/user/get-user-wallet-by-network"
        case createTransactionObject = "/user/create-transaction-object"
        case createNFTTransactionObject = "/user/create-nft-transaction-object"
        case getExchangeRate = "/user/get-exchange-rates"
        case sendTransaction = "/user/send-transaction"
        case sendNFTTransaction = "/user/send-nft-transaction"
        case estimateGasFee = "/user/estimate-gas-fee"
        case getTransactionList = "/user/get-transactions"
        case getAllTransactionList = "/user/get-all-transactions"
        case getTransactionDetail = "/user/get-transaction-details"
        case getNFTS = "/user/get-nfts"
        case getCurrencies = "/user/get-currencies"
        var url: String {
            return ApiServerPoints.staging.rawValue + self.rawValue
        }
    }
    enum ApiHeader {
        case contentType
        
        var header: HTTPHeaders {
            switch self {
            case .contentType:
                return ["Content-Type":"application/json"]
            }
        }
    }
    
    func getImageUrl(imageID: Int) -> String {
        return "https://s2.coinmarketcap.com/static/img/coins/64x64/\(imageID).png"
    }
    
    func call<T>(endPoint: ApiEndPoints, model: T.Type, method: HTTPMethod = .get,
                 parameters: Parameters?, apiHeader: ApiHeader = ApiHeader.contentType,
                 handler: @escaping (Swift.Result<T, ApiFailureError>) -> Void) where T: Codable {
        self.sessionManager.request(endPoint.url,
                                    method: method,
                                    parameters: parameters,
                                    encoding: JSONEncoding.default,
                                    headers: apiHeader.header) { $0.timeoutInterval = 60 }
            .validate(statusCode: 200..<505)
            .responseDecodable(completionHandler: { (apiResponse: DataResponse<T, AFError>) in
                print("API Response = \(apiResponse.result)")
                //                let statuscode = apiResponse.response?.statusCode
                
                // if statuscode == 200 {
                switch apiResponse.result {
                case .success(let response):
                    handler(.success(response))
                    
                case .failure(let error):
                    handler(.failure(ApiFailureError(message: error.localizedDescription)))
                }
            })
    }
    
}

struct ApiFailureError: Error {
    var message = ""
}
