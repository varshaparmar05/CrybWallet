//
//  RichTextView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 04/03/2022.
//

import Foundation
import SwiftUI
import UIKit

struct RichText: View {
	@State private var nsStr: NSAttributedString
	@State private var range = NSRange(location: 0, length: 0)

	private var font: UIFont = .appFont(size: 15)
	private var showBackground: Bool

	init(text: String?, font: UIFont = .appFont(size: 15), showBackground: Bool) {
		nsStr = text?.asAttributedString ?? NSAttributedString()
		self.font = font
		self.showBackground = showBackground
	}

	var body: some View {
		RichTextEditor(text: $nsStr, range: $range, font: font, isEditable: false, showBackground: showBackground)
	}
}

struct RichTextEditor: View {
	@Binding var text: NSAttributedString
	@Binding var range: NSRange
	var font: UIFont = .appFont(size: 15)
	var isEditable = true
	var showBackground: Bool = true
	var onTextSelected: ((NSRange) -> Void)?

	var body: some View {
		UIRichTextEditor(text: $text, range: $range, font: font, isEditable: isEditable)
			.if(showBackground) {
				$0.padding(22).background(R.color.surfaceLightGray.color)
			}
			.clipShape(RoundedRectangle(cornerRadius: 20))
			.padding(.horizontal, 16)
			.padding(.top, 24)
			.padding(.bottom, 15)
	}

	private struct UIRichTextEditor: UIViewRepresentable {
		@Binding var text: NSAttributedString
		@Binding var range: NSRange
		var font: UIFont
		var isEditable = true

		func makeUIView(context: Context) -> UITextView {
			let textView = UITextView()

			textView.autocapitalizationType = .sentences
			textView.isScrollEnabled = true
			textView.isSelectable = true
			textView.isEditable = isEditable
			textView.delegate = context.coordinator
			textView.backgroundColor = .clear
			textView.font = font

			return textView
		}

		func updateUIView(_ uiView: UITextView, context: Context) {
			uiView.attributedText = text
			uiView.selectedRange = range
            uiView.textColor = .black
		}

		func makeCoordinator() -> Coordinator {
			Coordinator(text: $text, range: $range)
		}

		class Coordinator: NSObject, UITextViewDelegate {
			var text: Binding<NSAttributedString>
			var range: Binding<NSRange>

			init(text: Binding<NSAttributedString>, range: Binding<NSRange>) {
				self.text = text
				self.range = range
			}

			func textViewDidChange(_ textView: UITextView) {
				text.wrappedValue = textView.attributedText
			}

			func textViewDidChangeSelection(_ textView: UITextView) {
				range.wrappedValue = textView.selectedRange
			}
		}
	}
}
