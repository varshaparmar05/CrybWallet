//
//  CommonState.swift
//  Cryb
//
//  Created by Yagnik Suthar on 07/02/22.
//

import Foundation
import Networking

enum CommonError: LocalizedError {
	case networkError(Error)

	var errorDescription: String? {
		switch self {
		case let .networkError(error):
			return "Network error: " + ((error as? Networking.NetworkingError)?.description ?? error.localizedDescription)
		}
	}
}
