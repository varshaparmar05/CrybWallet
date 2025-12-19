//
//  UserProfileView.swift
//  Cryb
//
//  Created by Yagnik Suthar on 14/02/22.
//

import Kingfisher
import SwiftUI

struct UserProfileView: View {
	private let name: String
	private let imagePath: String?
	private let image: Image?
	private let size: CGFloat

	init(name: String? = nil, imageUrl: String? = nil, uiImage: UIImage? = nil, radius: CGFloat = 83) {
		self.name = name ?? ""
		imagePath = imageUrl
		image = uiImage?.image
		size = radius
	}

	var body: some View {
		ZStack(alignment: .bottomTrailing) {
			if let path = imagePath {
				ImageView(imageURL: path)
					.frame(width: size, height: size)
					.clipShape(Circle())
			} else if let newImage = image {
				newImage
					.resizable()
					.scaledToFill()
					.frame(width: size, height: size)
					.clipShape(Circle())
			} else {
				StyledText(
					name.initials,
					font: R.font.karlaRegular(size: 40),
					color: .white
				)
				.frame(width: size, height: size)
				.background(linearGradientColor)
				.clipShape(Circle())
			}
		}
	}
}

struct UserProfileView_Previews: PreviewProvider {
	static var previews: some View {
		UserProfileView()
	}
}
