//
//  Chip.swift
//  Cryb
//
//  Created by Sacha on 22/03/2022.
//

import SwiftUI

struct Chip: View {
	let text: String
	let selected: Bool

	var body: some View {
		Text(text)
			.font(Font(UIFont.appFont(size: 13, weight: .bold)))
			.kerning(-0.2)
			.padding(.horizontal, 20)
			.padding(.vertical, 12)
			.background(dynamicBackground())
			.opacity(selected ? 1 : 0.4)
	}

	@ViewBuilder
	func dynamicBackground() -> some View {
		if selected {
			Capsule().stroke(linearGradientColor, lineWidth: 2)
		} else {
			Color(UIColor(red: 28 / 255.0, green: 27 / 255.0, blue: 41 / 255.0, alpha: 0.1)).clipShape(Capsule())
		}
	}
}

struct Chip_Previews: PreviewProvider {
	static var previews: some View {
		VStack {
			Chip(text: "Everyone", selected: false)
			Chip(text: "Admins", selected: true)
		}
	}
}
