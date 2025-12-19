//
//  HeaderTextField.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 16/03/2022.
//

import SwiftUI

struct HeaderTextField: View {
	@Environment(\.presentationMode) private var presentationMode

	@Binding var text: String
	let placeholder: String

	var body: some View {
		HStack {
			Button(action: {
				withAnimation {
					presentationMode.wrappedValue.dismiss()
				}
			}, label: {
				R.image.backArrow.image
			})
			TextField(placeholder, text: $text)
				.font(UIFont.appFont(size: 16).asFont)

			Spacer()

			if !text.isEmpty {
				Button(action: {
					text = ""
				}, label: {
					R.image.cross.image
				})
			}
		}
		.padding(.horizontal, 18)
	}
}

struct HeaderTextField_Previews: PreviewProvider {
	static var previews: some View {
		VStack {
			HeaderTextField(text: .constant(""), placeholder: "Type a Custom Name")
			Spacer()
		}

		VStack {
			HeaderTextField(text: .constant("New text"), placeholder: "Type a Custom Name")
			Spacer()
		}
	}
}
