//
//  ActivityIndicator.swift
//  Cryb
//
//  Created by Yagnik Suthar on 07/02/22.
//

import SwiftUI
import UIKit

struct ActivityIndicator: UIViewRepresentable {
	@Binding var isAnimating: Bool
	let style: UIActivityIndicatorView.Style
	let color: UIColor?

	public init(isAnimating: Binding<Bool> = .constant(true), style: UIActivityIndicatorView.Style = .medium, color: UIColor?) {
		_isAnimating = isAnimating
		self.style = style
		self.color = color
	}

	public func makeUIView(context: UIViewRepresentableContext<ActivityIndicator>) -> UIActivityIndicatorView {
		let view = UIActivityIndicatorView(style: style)
		if let color = color {
			view.color = color
		}
		return view
	}

	public func updateUIView(_ uiView: UIActivityIndicatorView, context: UIViewRepresentableContext<ActivityIndicator>) {
		isAnimating ? uiView.startAnimating() : uiView.stopAnimating()
	}
}
