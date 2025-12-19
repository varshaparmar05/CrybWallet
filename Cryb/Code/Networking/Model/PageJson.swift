//
//  PageJson.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 23/02/2022.
//

import Foundation

struct PageJson<T: Decodable>: Decodable {
	let count: Int
	let next: String?
	let results: [T]
}
