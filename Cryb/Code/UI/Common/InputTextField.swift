//
//  InputTextField.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import SwiftUI

struct InputTextField: View {
	let headerTitle: String
	let placeholder: String
	@Binding var text: String
	var validator: (() -> ValidationResult)?
	@Binding var validationResult: ValidationResult?
	var isSecure: Bool = false
	var showsValidation: Bool = true
	var showsHeader = true
	@State var isEditing = false
	var backgroundColor = Color.white

	var body: some View {
		VStack(spacing: 10) {
			if showsHeader {
				StyledText(
					headerTitle,
					font: R.font.karlaRegular(size: 14),
					color: R.color.darkGrey.color,
					kerning: 0.2
				)
				.frame(maxWidth: .infinity, alignment: .leading)
				.padding(EdgeInsets(top: 10, leading: 10, bottom: 0, trailing: 15))
			}

			textField
				.frame(height: 50)
				.font(R.font.karlaRegular(size: 15)?.asFont)
				.placeholder(when: text.isEmpty) {
					StyledText(
						placeholder,
						font: R.font.karlaRegular(size: 15),
						color: R.color.darkGrey.color.opacity(0.2),
						kerning: 0.3,
						lineSpacing: 0.79
					)
				}
				.foregroundColor(R.color.darkGrey.color)
				.padding(.horizontal, 20)
				.background(backgroundColor.clipShape(Capsule()))
				.overlay(overlayView)
                .disableAutocorrection(true)
		}
	}

	@ViewBuilder
	private var textField: some View {
		if !isSecure {
			TextField("", text: $text, onEditingChanged: {
				isEditing = $0
				if !$0 {
					validationResult = validator?()
				}
			})
		} else {
			SecureField("", text: $text, onCommit: {
				validationResult = validator?()
			})
		}
	}

	@ViewBuilder
	private var overlayView: some View {
		ZStack {
			if !isEditing {
				HStack {
					Spacer()
					switch validationResult {
					case let .invalid(reason):
						HStack {
							StyledText(
								reason,
								font: R.font.karlaRegular(size: 13),
								color: R.color.errorRed.color,
								kerning: 0.22,
								lineSpacing: 0.79
							)
							.padding(EdgeInsets(top: 2, leading: 4, bottom: 4, trailing: 2))
							.clipShape(Capsule())
							errorCrossView
								.padding(.trailing, 10)
						}
					case .valid:
						if showsValidation {
							checkmarkView
								.padding(.trailing, 10)
						}
					case .none:
						EmptyView()
					}
				}
			}
			Capsule().stroke(gradientBorderColor, lineWidth: 2)
		}
		.allowsHitTesting(false)
	}

	private var gradientBorderColor: LinearGradient {
		switch validationResult {
		case .invalid:
			return LinearGradient(
				colors: [R.color.errorRed.color],
				startPoint: .top,
				endPoint: .bottom
			)
		case .valid, .none:
			if isEditing {
				return linearGradientColor
			}
			return LinearGradient(
				colors: gradientColorsWithAlpha,
				startPoint: .topLeading,
				endPoint: .bottomTrailing
			)
		}
	}

	private var checkmarkView: some View {
		R.image.checkmark.image
			.padding(10)
			.clipShape(Circle())
	}

	private var errorCrossView: some View {
		R.image.iconErrorCross.image
			.padding(10)
			.clipShape(Circle())
	}
}

private extension View {
	func placeholder<Content: View>(
		when shouldShow: Bool,
		alignment: Alignment = .leading,
		@ViewBuilder placeholder: () -> Content
	) -> some View {
		ZStack(alignment: alignment) {
			placeholder().opacity(shouldShow ? 1 : 0).allowsHitTesting(false)
			self
		}
	}
}

struct InputTextField_Previews: PreviewProvider {
	static var previews: some View {
		InputTextField(headerTitle: "First Name", placeholder: "Please Select", text: .constant("Yagnik"), validationResult: .constant(.valid))
			.previewLayout(.sizeThatFits)
	}
}
