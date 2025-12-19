//
//  SwipeButton.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 08/03/2022.
//

import SwiftUI

struct SwipeButton: View {
	var text: String
	var width: CGFloat = 334
	let action: () -> Void

	@State private var offsetX: CGFloat = 0
	@State private var swipedToLimit: Bool = false

	private let handleSize: CGFloat = 76
	private let threshold: CGFloat = 20

	var body: some View {
		GeometryReader { geo in
			ZStack {
				swipedGradient(proxy: geo)
				HStack {
					handle(proxy: geo)
					Spacer()
				}
			}
			.background(background)
		}
		.frame(height: 76)
		.clipShape(Capsule())
	}

	private func handle(proxy: GeometryProxy) -> some View {
		Circle()
			.fill(sidewayGradient)
			.frame(width: handleSize, height: handleSize)
			.offset(x: offsetX, y: 0)
			.gesture(DragGesture(coordinateSpace: .local)
				.onChanged { value in
					dragOnChanged(value: value, totalWidth: proxy.size.width)

				}.onEnded { value in
					dragOnEnded(value: value, totalWidth: proxy.size.width)
				})
	}

	private var background: some View {
		ZStack {
			unswipedGradient

			StyledText(text, font: UIFont.appFont(size: 19), kerning: 0.2, style: .gradient)
		}
	}

	private var unswipedGradient: LinearGradient {
		LinearGradient(colors: [R.color.topBlueGradient.color.opacity(0.05), R.color.bottomBlueGradient.color.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing)
	}

	private func swipedGradient(proxy: GeometryProxy) -> some View {
		HStack {
			LinearGradient(colors: [R.color.topBlueGradient.color.opacity(0.7), R.color.bottomBlueGradient.color.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
				.frame(width: swipedToLimit ? proxy.size.width : offsetX + handleSize / 2)
			Spacer()
		}
	}

	private func dragOnChanged(value: DragGesture.Value, totalWidth: CGFloat) {
		let translation = value.translation.width
		let limit = totalWidth - handleSize

		if translation == limit {
			action()
		} else if translation > 0 {
			offsetX = translation > limit ? limit : value.translation.width
		}
	}

	func dragOnEnded(value: DragGesture.Value, totalWidth: CGFloat) {
		let translation = value.translation.width
		let limit = totalWidth - handleSize

		if translation > 0 && offsetX < limit {
			withAnimation {
				self.offsetX = 0
			}
		} else if offsetX == limit {
			action()
		}
	}
}

struct SwipeButton_Previews: PreviewProvider {
	static var previews: some View {
		SwipeButton(text: "Swipe to Enter", action: {})
			.padding(.horizontal, 22)
	}
}
