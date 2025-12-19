//
//  TransactionViewModel.swift
//  CrybWallet
//
//  Created by Varsha Parmar on 19/04/22.
//

import Foundation
class TransactionListingViewModel: NSObject {
    private var apiService = ApiManager.shared
    
    override init() {
        super.init()
    }
    
    func callTransactionItemListApi(with params: [String : Any], completion: @escaping (Swift.Result<TransactionResponse, Error>)->Void) {
        
        apiService.call(endPoint: .getTransactionList, model: TransactionResponse.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    
    func callAllTransactionHistoryApi(with params: [String : Any], completion: @escaping (Swift.Result<TransactionResponse, Error>)->Void) {
        
        apiService.call(endPoint: .getAllTransactionList, model: TransactionResponse.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func callTransactionDetail(with params: [String : Any], completion: @escaping (Swift.Result<TransactionDetailResponse, Error>)->Void) {
        
        apiService.call(endPoint: .getTransactionDetail, model: TransactionDetailResponse.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
}





