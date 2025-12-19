//
//  ButtonWithLeftImage.swift
//  Cryb
//
//  Created by Yagnik Suthar on 16/02/22.
//

import SwiftUI

struct ButtonWithLeftImage: View {
	let label: String
	let action: () -> Void
	let backColor: Color
	let textColor: Color
	let image: Image

	init(_ label: String, leftImage: Image, textColor: Color = R.color.lightBlack.color, bgColor: Color = .white, action: @escaping () -> Void) {
		self.label = label
		image = leftImage
		self.action = action
		self.textColor = textColor
		backColor = bgColor
	}

	var body: some View {
		Button {
			action()
		} label: {
			Group {
				HStack(spacing: 0) {
					Spacer().frame(width: 0, height: 40.0, alignment: .topLeading)
					self.image
						.resizable()
						.scaledToFit()
						.frame(width: 18, height: 18, alignment: .center)
					StyledText(
						label,
						font: R.font.karlaRegular(size: 15),
						color: textColor,
						kerning: 0.2
					)
					.padding(.leading, 18)
					.background(backColor)
					Spacer()
				}
			}
		}
		.padding(.leading, 23)
		.padding(.trailing, 20)
	}
}

struct ButtonWithLeftImage_Previews: PreviewProvider {
	static var previews: some View {
		ButtonWithLeftImage("Terms and condition", leftImage: R.image.iconTermsAndConditions.image) {
			// code
		}
		.previewLayout(.sizeThatFits)
	}
}
