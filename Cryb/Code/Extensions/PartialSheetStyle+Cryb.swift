//
//  PartialSheetStyle+Cryb.swift
//  Cryb
//
//  Created by Yagnik Suthar on 16/02/22.
//

import PartialSheet
import SwiftUI

extension PartialSheetStyle {
	static var crybStyle: PartialSheetStyle {
		PartialSheetStyle(
			background: .solid(.white),
			handlerBarStyle: .none,
			iPadCloseButtonColor: Color.black,
			enableCover: true,
			coverColor: Color.black.opacity(0.8),
			blurEffectStyle: nil,
			cornerRadius: 20,
			minTopDistance: 50
		)
	}
}
