//
//  SideMenu.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 17/02/2022.
//

import SwiftUI

struct SideMenu<MenuContent: View>: ViewModifier {
	@Binding var isShowing: Bool
	let width: CGFloat
	let padding: CGFloat
	private let menuContent: () -> MenuContent

	public init(isShowing: Binding<Bool>,
	            width: CGFloat,
	            padding: CGFloat,
	            @ViewBuilder menuContent: @escaping () -> MenuContent) {
		_isShowing = isShowing
		self.width = width
		self.padding = padding
		self.menuContent = menuContent
	}

	func body(content: Content) -> some View {
		let drag = DragGesture().onEnded { event in
			if event.translation.width < -100 {
				withAnimation {
					self.isShowing = false
				}
			}
		}

		return GeometryReader { geometry in
			ZStack(alignment: .leading) {
				content
					.disabled(isShowing)
					.frame(width: geometry.size.width, height: geometry.size.height)
					.offset(x: self.isShowing ? width : 0)

				menuContent()
					.frame(width: width - padding)
					.transition(.move(edge: .leading))
					.offset(x: self.isShowing ? 0 : -width)
			}
			.gesture(drag)
		}
	}
}

extension View {
	func sideMenu<MenuContent: View>(
		isShowing: Binding<Bool>,
		width: CGFloat,
		padding: CGFloat = 0,
		@ViewBuilder menuContent: @escaping () -> MenuContent
	) -> some View {
		modifier(SideMenu(isShowing: isShowing, width: width, padding: padding, menuContent: menuContent))
	}
}
