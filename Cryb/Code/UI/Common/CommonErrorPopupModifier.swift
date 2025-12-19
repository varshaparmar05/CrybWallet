//
//  CommonErrorPopupModifier.swift
//  Cryb
//
//  Created by Yagnik Suthar on 07/02/22.
//

import Foundation
import PopupView
import SwiftUI

extension View {
	func refreshing<T: Refreshing>(
		_ refreshing: T,
		isRefreshing: Binding<Bool>,
		completion: (() -> Void)? = nil
	) -> some View {
		modifier(
			RefreshingModifier(
				refreshing: refreshing,
				isRefreshing: isRefreshing,
				completion: completion
			)
		)
	}
}

struct CommonErrorPopupModifier: ViewModifier {
	@Binding var isErrorPresented: Bool
	var error: String
	let topPadding: CGFloat
	let dismissCallback: (() -> Void)?

	func body(content: Content) -> some View {
		content.popup(
			isPresented: $isErrorPresented,
			type: .toast,
			position: .top,
			autohideIn: 5,
			closeOnTapOutside: true,
			dismissCallback: {
				isErrorPresented = false
				dismissCallback?()
			},
			view: {
				StyledText(
					error,
					font: R.font.karlaRegular(size: 18),
					color: .white
				)
				.padding(.top, topPadding)
				.frame(maxWidth: .infinity)
				.frame(alignment: .bottom)
				.padding(.bottom, 20)
				.background(R.color.errorRed.color)
				.opacity(isErrorPresented ? 1 : 0)
			}
		)
	}
}

extension View {
	func commonErrorPopup<E: LocalizedError>(
		isPresented: Binding<Bool>,
		error: E?,
		topPadding: CGFloat = 50,
		dismissCallback: (() -> Void)? = nil
	) -> some View {
		modifier(
			CommonErrorPopupModifier(
				isErrorPresented: isPresented,
				error: error?.localizedDescription ?? "",
				topPadding: topPadding,
				dismissCallback: dismissCallback
			)
		)
	}
}
