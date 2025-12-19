//
//  CustomMessageContainerView.swift
//  Cryb
//
//  Created by Sacha on 24/02/2022.
//

import Kingfisher
import SwiftUI

struct CustomMessageContainerView: View {
	let avatarURL: URL?
	let authorName: String
	let createdAt: Date
	let message: String
	let numberOfLikes: Int
	let tap: () -> Void

	var body: some View {
		HStack(alignment: .top, spacing: 13) {
			if let avatarURL = avatarURL {
				ImageView(imageURL: avatarURL.absoluteString)
					.frame(width: 32, height: 32)
					.clipShape(Circle())
			} else {
                Text(verbatim: authorName.initials)
                    .frame(width: 32, height: 32, alignment: .center)
                    
                    .overlay(
                        Circle()
                        .stroke(Color.gray, lineWidth:1)
                        .frame(width: 32, height:32)
                        .padding(1)
                    )
                        
			}
			VStack(alignment: .leading, spacing: 5) {
				HStack(spacing: 8) {
					Text(authorName)
						.foregroundColor(R.color.orange.color)
						.font(R.font.karlaBold(size: 15)?.asFont)
					Text(createdAt.timeSinceNow)
						.foregroundColor(.black.opacity(0.4))
						.font(R.font.karlaRegular(size: 12)?.asFont)
				}

				Text(message)
					.foregroundColor(Color(hex: "##161C26"))
					.font(R.font.karlaRegular(size: 14)?.asFont)

				if numberOfLikes > 0 {
					HStack(spacing: 5) {
						if numberOfLikes > 0 {
							reaction(text: "❤️ \(numberOfLikes)")
						}
					}
					.padding(.top, 30)
				}
			}
			Spacer()
		}
		.padding(.leading, 14)
		.padding(.trailing, 23)
		.padding(.vertical, 12)
	}

	func reaction(text: String) -> some View {
		Text(text)
			.foregroundColor(.red)
			.font(R.font.karlaRegular(size: 12)?.asFont)
			.padding(.leading, 12)
			.padding(.trailing, 12)
			.background(
				RoundedRectangle(cornerRadius: 13)
					.fill(R.color.orange.color.opacity(0.2))
					.frame(height: 26))
	}
}

struct CustomMessageContainerView_Previews: PreviewProvider {
	static var previews: some View {
		return CustomMessageContainerView(
			avatarURL: URL(string: "https://www.google.com"),
			authorName: "Jordyncalzoni",
			createdAt: Date(),
			message: "Heads up @everyone We are about to start changing some things around in our Discord!!!!! Don't panic! Be on the lookout for a message from @Joshua Jake  announcing when we are done! 😄 It is going to be AWESOME!",
			numberOfLikes: 123,
			tap: {}
		)
	}
}
