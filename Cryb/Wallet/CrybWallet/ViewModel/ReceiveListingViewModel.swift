//
//  ReceiveListingViewModel.swift
//  Wallet
//
//  Created by kaushal panchal on 05/04/22.
//

import Foundation
class ReceiveListingViewModel: NSObject {
    private var apiService = ApiManager.shared
    
    override init() {
        super.init()
    }
    
    func callReceivedItemListApi(with params: [String : Any], completion: @escaping (Swift.Result<ReceiveItemModel, Error>)->Void) {
        
        apiService.call(endPoint: .getplatfomtokens, model: ReceiveItemModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func callGetUserWalletByNetworkApi(with params: [String : Any], completion: @escaping (Swift.Result<GetUserWalletAddressModel, Error>)->Void) {
        
        apiService.call(endPoint: .getUserWalletByNetwork, model: GetUserWalletAddressModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
