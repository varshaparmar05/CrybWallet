//
//  EncodingErrors.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 03/03/2022.
//

import Foundation

enum EncodingError: Error {
	case encodingFailed

	var localizedDescription: String {
		switch self {
		case .encodingFailed:
			return "Failed to encode file"
		}
	}
}
