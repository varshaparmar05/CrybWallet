//
//  Logger.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 31/03/2022.
//

import Foundation

final class Logger {
	static func error(_ message: String) {
		print("\n❌ Error: \(message)\n")
	}

	static func success(_ message: String) {
		print("\n✅ Success: \(message)\n")
	}

	static func warning(_ message: String) {
		print("\n⚠️ Warning: \(message)\n")
	}

	static func debug(_ message: String) {
		print("\n🪲 Debug: \(message)\n")
	}
}
