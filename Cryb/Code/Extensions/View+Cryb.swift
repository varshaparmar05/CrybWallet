//
//  View+Cryb.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 17/02/2022.
//

import Foundation
import SwiftUI

extension View {
	@ViewBuilder func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
		if condition {
			transform(self)
		} else {
			self
		}
	}

	var gradientCapsuleBorder: some View {
		modifier(GradientCapsuleBorder())
	}

	func fade(duration: CGFloat = 0.5) -> some View {
		modifier(Fade(duration: duration))
	}
}

struct GradientCapsuleBorder: ViewModifier {
	func body(content: Content) -> some View {
		content
			.background(Capsule().strokeBorder(linearGradientColorAlpha, lineWidth: 2))
			.clipShape(Capsule())
	}
}

struct Fade: ViewModifier {
	var duration: CGFloat

	func body(content: Content) -> some View {
		content
			.animation(.easeInOut(duration: duration))
			.transition(.opacity)
	}
}
