//
//  CommunityErrors.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 07/03/2022.
//

import Foundation
import Networking

public enum UpdateGuidelinesError: Error {
	case notAdmin, unknown(String?)
}

extension Error {
	var asUpdateGuidelinesError: UpdateGuidelinesError {
		if let networkingError = self as? NetworkingError {
			if let errorsSet = networkingError.toErrorsSet() {
				switch errorsSet.errorType {
				case "PermissionDenied": return .notAdmin
				default: return .unknown(errorsSet.errors.first?.message)
				}
			}
		}
		return .unknown("Something went wrong")
	}
}
