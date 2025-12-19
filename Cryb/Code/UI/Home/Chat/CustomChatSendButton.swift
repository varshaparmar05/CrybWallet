//
//  CustomChatSendButton.swift
//  Cryb
//
//  Created by Sacha on 25/02/2022.
//

import SwiftUI

struct CustomChatSendButton: View {
	let isEnabled: Bool
	let onTap: () -> Void

	var body: some View {
		if isEnabled {
			Button(action: onTap, label: {
				ZStack {
					Circle().fill(
						LinearGradient(
							gradient:
							Gradient(colors: [
								R.color.topBlueGradient.color,
								R.color.bottomBlueGradient.color
							]),
							startPoint: .topLeading,
							endPoint: .bottomTrailing
						)
					)
					.frame(width: 36, height: 36)

					Image("ChatSendIcon")
						.resizable()
						.scaledToFit()
						.frame(width: 17, height: 17)
						.padding(.leading, 2)
				}
				.opacity(isEnabled ? 1 : 0.5)
				.padding(.horizontal, 4)
				.padding(.vertical, 4)
			})
			.disabled(!isEnabled)
		}
	}
}
