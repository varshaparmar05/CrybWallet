//
//  TokenViewModel.swift
//  Wallet
//
//  Created by Varsha Parmar on 04/04/22.
//

import Foundation

class WalletViewModel: NSObject {
    private var apiService = ApiManager.shared
    
    override init() {
        super.init()
    }
    
    func callPortfolioListApi(with params: [String : Any], completion: @escaping (Swift.Result<WalletResponse, Error>)->Void) {
        
        apiService.call(endPoint: .getWalletPortfolio, model: WalletResponse.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func callNFTListApi(with params: [String : Any], completion: @escaping (Swift.Result<NFTItemModel, Error>)->Void) {
        
        apiService.call(endPoint: .getNFTS, model: NFTItemModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func callGroupAPI(with params: [String : Any], completion: @escaping (Swift.Result<WalletGroup, Error>)->Void) {
        
        apiService.call(endPoint: .getGroupidWithPublicKey, model: WalletGroup.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
   
}
