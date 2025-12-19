//
//  CapsuleButton.swift
//  Cryb
//
//  Created by Yagnik Suthar on 03/02/22.
//

import SwiftUI

enum Style {
	case regular
	case gradient
	case blue
	case black
}

struct LargeCapsuleButton: View {
	let label: String
	let style: Style
	let textStyle: TextStyle
	let font: UIFont
	let height: CGFloat
	let action: () -> Void

	init(_ label: String, style: Style = .regular, textStyle: TextStyle = .regular, font: UIFont = UIFont.appFont(size: 15, weight: .bold), height: CGFloat = 54, action: @escaping () -> Void) {
		self.label = label
		self.style = style
		self.textStyle = textStyle
		self.font = font
		self.height = height
		self.action = action
	}

	var body: some View {
		Button {
			action()
		} label: {
			StyledText(
				label,
				font: font,
				color: foregroundColor,
				kerning: 0,
				style: textStyle
			)
			.padding(.vertical, 10)
			.padding(.horizontal, 15)
			.frame(minWidth: 70, maxWidth: .infinity, minHeight: height)
			.background(backgroundColor)
			.clipShape(Capsule())
		}
		.frame(maxWidth: .infinity)
	}

	var foregroundColor: Color {
		switch style {
		case .regular:
			return .black // need to assign gradient color
		default:
			return .white
		}
	}

	var backgroundColor: some View {
		Group {
			switch style {
			case .regular:
				LinearGradient(
					colors: [.clear],
					startPoint: .top,
					endPoint: .bottom
				)
			case .gradient:
				linearGradientColor
			case .blue:
				R.color.crybBlue.color
			case .black:
				R.color.lightBlack.color
			}
		}
	}
}

struct SmallCapsuleButton: View {
	let label: String
	let style: Style
	let font: UIFont
	let width: CGFloat
	let height: CGFloat
	let action: () -> Void

	init(_ label: String, style: Style = .regular, font: UIFont = UIFont.appFont(size: 15), width: CGFloat = 78, height: CGFloat = 54, action: @escaping () -> Void) {
		self.label = label
		self.style = style
		self.font = font
		self.width = width
		self.height = height
		self.action = action
	}

	var body: some View {
		Button {
			action()
		} label: {
			StyledText(
				label,
				font: font,
				color: .white,
				kerning: 0.32
			)
			.padding(.vertical, 10)
			.padding(.horizontal, 15)
			.frame(minWidth: width, minHeight: height)
			.background(backgroundColor)
			.clipShape(Capsule())
		}
	}

	var backgroundColor: some View {
		Group {
			switch style {
			case .regular:
				LinearGradient(
					colors: [.clear],
					startPoint: .top,
					endPoint: .bottom
				)
			case .gradient:
				linearGradientColor
			case .blue:
				R.color.crybBlue.color
			case .black:
				R.color.lightBlack.color
			}
		}
	}
}

struct Capsule_Previews: PreviewProvider {
	static var previews: some View {
		VStack {
			LargeCapsuleButton("Large", style: .gradient) {}
				.previewLayout(.sizeThatFits)

			LargeCapsuleButton("Large", style: .black) {}
				.previewLayout(.sizeThatFits)

			LargeCapsuleButton("Large", style: .blue) {}
				.previewLayout(.sizeThatFits)

			LargeCapsuleButton("Large", textStyle: .gradient) {}
				.previewLayout(.sizeThatFits)

			SmallCapsuleButton("Small", style: .gradient) {}
				.previewLayout(.sizeThatFits)
		}
	}
}
