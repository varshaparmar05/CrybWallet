//
//  CoinExchangeViewModel.swift
//  Wallet
//
//  Created by Varsha Parmar on 07/04/22.
//

import Foundation
import Alamofire

class CoinExchangeViewModel: NSObject {
    private var apiService = ApiManager.shared
    
    override init() {
        super.init()
    }
    func callRateExchangeAPI(completion: @escaping (Swift.Result<CoinExchangeModel, Error>)->Void) {
        
        apiService.call(endPoint: .getExchangeRate, model: CoinExchangeModel.self, method: .get, parameters: nil) { result in
            switch result {
            case .success(let resultData):
                completion(.success(resultData))
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func CallExchange()
    {
        AF.request((ApiManager.shared.apiServerPoints?.rawValue ?? "") + ApiManager.ApiEndPoints.getExchangeRate.rawValue).response { response in
            switch response.result {
            case .success:
                if let data = response.data {
                    if let Dictrates = try? JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String: Any]
                    {
                        print("All Ratess")
                        if let rasu =   Dictrates["result"] {
                            let result = rasu as! [String :Any]
                            let Rates = result["rates"] as! [String :Any]
                            do {
                                
                                let data = try NSKeyedArchiver.archivedData(withRootObject: Rates, requiringSecureCoding: false)
                                UserDefaults.standard.set(data, forKey: "AllExchangeRate")
                                
                            } catch let error {
                                print(error)
                            }
                        }
                      
                   
                    }
                }
            case .failure(let error):
                print("Error:", error)
            }
        }
    }
}
