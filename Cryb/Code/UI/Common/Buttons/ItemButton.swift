//
//  ItemButton.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 16/03/2022.
//

import SwiftUI

struct ItemButton: View {
	var leadingIcon: Image?
	var leadingText: String

	var trailingText: String?
	var trailingIcon: Image?

	var onTap: (() -> Void)?

	var body: some View {
		Button(
			action: { onTap?() },
			label: {
				HStack(spacing: 0) {
					if let icon = leadingIcon {
						icon
							.resizable()
							.scaledToFit()
							.frame(width: 22, height: 22)
							.padding(.leading, 19)
					}

					StyledText(
						leadingText,
						font: UIFont.appFont(size: 14, weight: .bold),
						kerning: -0.2
					)
					.lineLimit(1)
					.padding(.leading, leadingIcon != nil ? 12 : 22)

					Spacer()

					if let text = trailingText {
						StyledText(
							text,
							font: UIFont.appFont(size: 14),
							kerning: -0.2
						)
						.lineLimit(1)
						.frame(maxWidth: 96, alignment: .trailing)
						.padding(.leading, 12)
						.padding(.trailing, trailingIcon != nil ? 8 : 26)
					}

					if let icon = trailingIcon {
						icon
							.resizable()
							.scaledToFit()
							.frame(width: 20, height: 20)
							.padding(.trailing, 11)
					}
				}
			}
		)
		.frame(height: 49)
		.gradientCapsuleBorder
		.disabled(onTap == nil)
	}
}

struct ItemButton_Previews: PreviewProvider {
	static var previews: some View {
		VStack {
			ItemButton(leadingText: "Admin Settings", onTap: {})
			ItemButton(leadingIcon: R.image.channels.image, leadingText: "Admin Settings", trailingText: "43 Members", trailingIcon: R.image.rightArrow.image, onTap: {})
			ItemButton(leadingIcon: R.image.channels.image, leadingText: "Admin Settings", trailingIcon: R.image.rightArrow.image, onTap: {})
			ItemButton(leadingIcon: R.image.randomChannelIcon.image, leadingText: "Admin Settings", trailingText: "43 Members", onTap: {})
		}
	}
}
