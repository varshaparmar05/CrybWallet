//
//  CoinJson.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 23/02/2022.
//

import Foundation

struct CoinJson: Decodable {
	let id: String
	let name, symbol: String?
	let logo: AssetJson?
}

extension CoinJson {
	var asModel: Coin {
		Coin(id: id, name: name, symbol: symbol, logo: logo?.asModel)
	}
}
