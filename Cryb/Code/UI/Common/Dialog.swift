//
//  Dialog.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 10/03/2022.
//

import SwiftUI

struct CustomDialog<DialogContent: View>: ViewModifier {
	@Binding var isShowing: Bool // set this to show/hide the dialog
	let dialogContent: DialogContent

	init(isShowing: Binding<Bool>,
	     @ViewBuilder dialogContent: () -> DialogContent) {
		_isShowing = isShowing
		self.dialogContent = dialogContent()
	}

	func body(content: Content) -> some View {
		ZStack {
			content
			if isShowing {
				Rectangle().foregroundColor(Color.black.opacity(0.6))
				ZStack {
					dialogContent
						.background(
							RoundedRectangle(cornerRadius: 20)
								.foregroundColor(.white))
				}.padding(40)
			}
		}
	}
}

extension View {
	func dialog<DialogContent: View>(
		isShowing: Binding<Bool>,
		@ViewBuilder dialogContent: @escaping () -> DialogContent
	) -> some View {
		modifier(CustomDialog(isShowing: isShowing, dialogContent: dialogContent))
	}
}
