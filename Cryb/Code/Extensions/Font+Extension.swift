//
//  Font+Extension.swift
//  Cryb
//
//  Created by Yagnik Suthar on 03/02/22.
//

import SwiftUI
import UIKit

extension UIFont {
	var asFont: Font {
		Font(self as CTFont)
	}

	static func appFont(size: CGFloat = 15, weight: UIFont.Weight = .regular) -> UIFont {
		switch weight {
		case .bold: return R.font.karlaBold(size: size)!
		default: return R.font.karlaRegular(size: size)!
		}
	}
}
