//
//  PropertyValidating.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Foundation

protocol PropertyValidating {
	func optionalAwareValidation(
		validator: () -> ValidationResult,
		currentValidation: ReferenceWritableKeyPath<Self, ValidationResult?>
	)
}

extension PropertyValidating {
	func optionalAwareValidation(
		validator: () -> ValidationResult,
		currentValidation: ReferenceWritableKeyPath<Self, ValidationResult?>
	) {
		let newValidation = validator()

		switch (self[keyPath: currentValidation], newValidation) {
		case (.invalid, _), (.valid, _), (.none, .valid):
			self[keyPath: currentValidation] = newValidation
		case (.none, .invalid):
			break
		}
	}
}
