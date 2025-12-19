//
//  InfoGridItemView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 14/03/2022.
//

import SwiftUI

struct InfoGridItemView: View {
	let title: String
	let color: Color
	let isNew: Bool

	var body: some View {
		ZStack(alignment: .leading) {
			isNew ? Color(red: 86 / 255.0, green: 117 / 255.0, blue: 235 / 255.0) : color.opacity(0.15)

			HStack(spacing: 0) {
				VStack {
					Spacer()
					StyledText(
						title,
						font: UIFont.appFont(size: 14, weight: .bold),
						color: isNew ? .white : Color(red: 22 / 255.0, green: 28 / 255.0, blue: 38 / 255.0)
					)
					.lineLimit(3)
				}
				.padding(.top, 7)
				.padding(.bottom, 13)

				Spacer()

				if isNew {
					VStack(alignment: .trailing) {
						StyledText("New", font: UIFont.appFont(size: 13, weight: .bold), style: .gradient)
							.foreground(sidewayGradient)
							.padding(.horizontal, 10)
							.padding(.vertical, 8)
							.background(Capsule().fill(.white))
						Spacer()
					}
					.padding(.top, 7)
				}
			}
			.padding(.leading, 13)
			.padding(.trailing, 7)
		}
		.frame(height: 66)
		.clipShape(RoundedCorner(radius: 20))
		.padding(.top, 10)
	}
}

struct InfoGridItemView_Previews: PreviewProvider {
	static var previews: some View {
		VStack {
			InfoGridItemView(title: "🔑 Keys", color: Color(hex: "#00A7FF"), isNew: false)
				.padding(.horizontal, 100)
			InfoGridItemView(title: "📱Social Media", color: Color(hex: "#5675EB"), isNew: true)
				.padding(.horizontal, 100)
			InfoGridItemView(title: "💰 Tokenomics", color: Color(hex: "#5675EB"), isNew: true)
				.padding(.horizontal, 100)
		}
	}
}
