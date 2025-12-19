//
//  Coin.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 22/02/2022.
//

struct Coin: Equatable, Hashable {
	let id: String
	let name, symbol: String?
	let logo: Asset?
}
