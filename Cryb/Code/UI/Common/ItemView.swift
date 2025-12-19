//
//  ItemView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 16/03/2022.
//

import SwiftUI

struct ItemView: View {
	let imageUrl: String?
	let text: String
	let icon: Image
	var enableIconTap: Bool = false
	var onTapIcon: (() -> Void)?

	var body: some View {
		HStack(spacing: 0) {
			if let imageUrl = imageUrl {
				ImageView(imageURL: imageUrl)
					.frame(width: 30, height: 30)
					.clipShape(Circle())
			} else {
				R.image.avatar.image
					.resizable()
					.scaledToFill()
					.frame(width: 30, height: 30)
			}

			StyledText(text, font: UIFont.appFont(size: 13, weight: .bold))
				.padding(.leading, 18)

			Spacer()

			if enableIconTap {
				Button(action: { onTapIcon?() }, label: {
					image
				})
			} else {
				image
			}
		}
		.padding(.horizontal, 18)
	}

	private var image: some View {
		icon
			.resizable()
			.scaledToFill()
			.frame(width: 22, height: 22)
	}
}

struct ItemView_Previews: PreviewProvider {
	static var previews: some View {
		VStack {
			ItemView(imageUrl: "", text: "Sixto Rodriguez", icon: R.image.checkmark.image)
			ItemView(imageUrl: "", text: "Sixto Rodriguez", icon: R.image.checkmark.image, enableIconTap: false)
		}
	}
}
