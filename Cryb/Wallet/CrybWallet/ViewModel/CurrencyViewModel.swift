//
//  CurrencyViewModel.swift
//  Cryb
//
//  Created by kaushal panchal on 29/06/22.
//

import Foundation
import Alamofire

class CurrencyViewModel: NSObject {
    private var apiService = ApiManager.shared
    
    override init() {
        super.init()
    }
    func callCurrencyAPI(completion: @escaping (Swift.Result<CurrencyModel, Error>)->Void) {
        
        apiService.call(endPoint: .getCurrencies, model: CurrencyModel.self, method: .get, parameters: nil) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
