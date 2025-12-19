//
//  Codable+Extension.swift
//  Cryb
//
//  Created by Yagnik Suthar on 07/02/22.
//

import Foundation
import Networking

extension Encodable {
	var params: Params? {
		guard let data = try? JSONEncoder().encode(self) else { return nil }
		return (try? JSONSerialization.jsonObject(with: data, options: .allowFragments)).flatMap { $0 as? [String: AnyHashable] }
	}
}

public extension NetworkingJSONDecodable where Self: Decodable {
	static func decode(_ json: Any) throws -> Self {
		let decoder = JSONDecoder()
		let data = try JSONSerialization.data(withJSONObject: json, options: [])
		let model = try decoder.decode(Self.self, from: data)
		return model
	}
}
