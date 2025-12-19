//
//  CustomInputView.swift
//  Cryb
//
//  Created by Sacha on 25/02/2022.
//

import SwiftUI

struct CustomInputView: View {
	let text: Binding<String>
	@State var textHeight: CGFloat = 0

	var textFieldHeight: CGFloat {
		let minHeight: CGFloat = 32
		let maxHeight: CGFloat = 180

		if textHeight < minHeight {
			return minHeight
		}

		if textHeight > maxHeight {
			return maxHeight
		}

		return textHeight
	}

	var body: some View {
		ZStack {
			if text.wrappedValue.isEmpty {
				HStack {
					Text("Type a message")
						.font(R.font.karlaRegular(size: 14)?.asFont)
						.foregroundColor(Color.black.opacity(0.4))
						.padding(.leading, 22)
					Spacer()
				}
			}
			DynamicHeightTextField(text: text, height: $textHeight)
				.frame(height: textFieldHeight)
				.padding(.vertical, 8)
				.padding(.horizontal, 14)
		}
		.background(Color.black.opacity(0.05))
		.cornerRadius(textFieldHeight < 40 ? 70 : 20)
	}
}

// Inspired from https://lostmoa.com/blog/DynamicHeightForTextFieldInSwiftUI/
struct DynamicHeightTextField: UIViewRepresentable {
	@Binding var text: String
	@Binding var height: CGFloat

	func makeUIView(context: Context) -> UITextView {
		let textView = UITextView()

		textView.isEditable = true
		textView.isUserInteractionEnabled = true

		textView.isScrollEnabled = true
		textView.alwaysBounceVertical = false

		textView.text = text
		textView.backgroundColor = UIColor.clear

		context.coordinator.textView = textView
		textView.delegate = context.coordinator
		textView.layoutManager.delegate = context.coordinator
		textView.font = UIFont.systemFont(ofSize: 14, weight: .regular)

		return textView
	}

	func updateUIView(_ uiView: UITextView, context: Context) {
		if uiView.text != text {
			uiView.text = text
		}
	}

	func makeCoordinator() -> Coordinator {
		return Coordinator(dynamicHeightTextField: self)
	}

	class Coordinator: NSObject, UITextViewDelegate, NSLayoutManagerDelegate {
		var dynamicHeightTextField: DynamicHeightTextField

		init(dynamicHeightTextField: DynamicHeightTextField) {
			self.dynamicHeightTextField = dynamicHeightTextField
		}

		func textViewDidChange(_ textView: UITextView) {
			dynamicHeightTextField.text = textView.text
		}

		weak var textView: UITextView?

		func layoutManager(
			_ layoutManager: NSLayoutManager,
			didCompleteLayoutFor textContainer: NSTextContainer?,
			atEnd layoutFinishedFlag: Bool
		) {
			DispatchQueue.main.async { [weak self] in
				guard let view = self?.textView else {
					return
				}
				let size = view.sizeThatFits(view.bounds.size)
				if self?.dynamicHeightTextField.height != size.height {
					self?.dynamicHeightTextField.height = size.height
				}
			}
		}
	}
}
