//
//  StyledText.swift
//  Cryb
//
//  Created by Yagnik Suthar on 03/02/22.
//

import SwiftUI

enum TextStyle {
	case gradient
	case regular
}

struct StyledText: View {
	private let content: String
	private let color: Color
	private let kerning: CGFloat
	private let lineSpacing: CGFloat
	private let isUnderlined: Bool
	private let font: UIFont
	private let style: TextStyle

	private static var defaultFont: UIFont { R.font.karlaRegular(size: 14) ?? UIFont.systemFont(ofSize: 14) }

	init(
		_ content: String,
		font: UIFont? = defaultFont,
		color: Color = R.color.lightBlack.color,
		kerning: CGFloat = 0,
		lineSpacing: CGFloat = 0.4,
		isUnderlined: Bool = false,
		style: TextStyle = .regular
	) {
		self.content = content
		self.font = font ?? Self.defaultFont
		self.color = color
		self.kerning = kerning
		self.isUnderlined = isUnderlined
		self.lineSpacing = lineSpacing
		self.style = style
	}

	var body: some View {
		switch style {
		case .gradient:
			if #available(iOS 15.0, *) {
				baseText
					.if(style == .gradient) {
						$0.foregroundStyle(
							.linearGradient(
								colors: gradientColor,
								startPoint: .top,
								endPoint: .bottom
							))
					}
			} else {
				baseText
					.gradientForeground(colors: gradientColor)
			}
		case .regular:
			baseText
				.foregroundColor(color)
		}
	}

	private var baseText: some View {
		Text(content)
			.font(font.asFont)
			.kerning(kerning)
			.if(isUnderlined) {
				($0 as Text).underline()
			}
			.lineSpacing(lineSpacing)
	}
}

extension View {
	public func gradientForeground(colors: [Color]) -> some View {
		overlay(
			LinearGradient(
				colors: colors,
				startPoint: .topLeading,
				endPoint: .bottomTrailing
			)
		)
		.mask(self)
	}
}
