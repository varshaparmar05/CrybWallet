//
//  SendListingViewModel.swift
//  Wallet
//
//  Created by kaushal panchal on 05/04/22.
//

import Foundation
class SendListingViewModel: NSObject {
    private var apiService = ApiManager.shared
    
    override init() {
        super.init()
    }
    
    func callSendItemListApi(with params: [String : Any], completion: @escaping (Swift.Result<SendItemModel, Error>)->Void) {
        
        apiService.call(endPoint: .getWalletPortfolio, model: SendItemModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func callCreateTransactionObjectforBTCApi(with params: [String : Any], completion: @escaping (Swift.Result<CreateTransactionBTCModel, Error>)->Void) {
        
        print("Print Transaction parameters")
        apiService.call(endPoint: .createTransactionObject, model: CreateTransactionBTCModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func callCreateTransactionObjectApi(with params: [String : Any], completion: @escaping (Swift.Result<CreateTransactionModel, Error>)->Void) {
        
        print("Print Transaction parameters")
        apiService.call(endPoint: .createTransactionObject, model: CreateTransactionModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func callCreateNFTTransactionObjectApi(with params: [String : Any], completion: @escaping (Swift.Result<CreateTransactionModel, Error>)->Void) {
        
        print("Print Transaction parameters")
        apiService.call(endPoint: .createNFTTransactionObject, model: CreateTransactionModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func callEstimateGasFeesApi(with params: [String : Any], completion: @escaping (Swift.Result<EstimateGasFeesModel, Error>)->Void) {
        
        apiService.call(endPoint: .estimateGasFee, model: EstimateGasFeesModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func callSendTransactionApi(with params: [String : Any], completion: @escaping (Swift.Result<SendTransactionModel, Error>)->Void) {
        
        apiService.call(endPoint: .sendTransaction, model: SendTransactionModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func callSendNFTTransactionApi(with params: [String : Any], completion: @escaping (Swift.Result<SendTransactionModel, Error>)->Void) {
        
        apiService.call(endPoint: .sendNFTTransaction, model: SendTransactionModel.self, method: .post, parameters: params) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
