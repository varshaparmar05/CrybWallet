//
//  ColorResurace+Extension.swift
//  Cryb
//
//  Created by Yagnik Suthar on 07/02/22.
//

import Foundation
import Rswift
import SwiftUI
import UIKit

extension ColorResource {
	var color: Color {
		Color(name, bundle: nil)
	}

	var uiColor: UIColor {
		UIColor(named: name)!
	}
}

extension ImageResource {
	var uiImage: UIImage {
		UIImage(named: name)!
	}

	var image: Image {
		Image(uiImage: uiImage)
	}
}

extension Color {
	init(hex: String) {
		let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
		var int: UInt64 = 0
		Scanner(string: hex).scanHexInt64(&int)
		let alpha, red, green, blue: UInt64
		switch hex.count {
		case 3: // RGB (12-bit)
			(alpha, red, green, blue) = (255, (int >> 8) * 17, (int >> 4 & 0xf) * 17, (int & 0xf) * 17)
		case 6: // RGB (24-bit)
			(alpha, red, green, blue) = (255, int >> 16, int >> 8 & 0xff, int & 0xff)
		case 8: // ARGB (32-bit)
			(alpha, red, green, blue) = (int >> 24, int >> 16 & 0xff, int >> 8 & 0xff, int & 0xff)
		default:
			(alpha, red, green, blue) = (1, 1, 1, 0)
		}

		self.init(
			.sRGB,
			red: Double(red) / 255,
			green: Double(green) / 255,
			blue: Double(blue) / 255,
			opacity: Double(alpha) / 255
		)
	}
}
