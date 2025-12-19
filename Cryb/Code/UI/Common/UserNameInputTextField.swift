//
//  UserNameInputTextField.swift
//  Cryb
//
//  Created by Yagnik Suthar on 18/02/22.
//

import SwiftUI

struct UserNameInputTextField: View {
	let placeholder: String
	@Binding var text: String
	var validator: (() -> ValidationResult)?
	@Binding var validationResult: ValidationResult?
	@Binding var showsValidation: Bool
	@State var isEditing = false
	var backgroundColor = Color.white

	var body: some View {
		VStack(spacing: 10) {
			textField
				.frame(height: 50)
				.font(R.font.karlaRegular(size: 15)?.asFont)
				.placeholder(when: text.isEmpty) {
					StyledText(
						placeholder,
						font: R.font.karlaRegular(size: 15),
						color: R.color.darkGrey.color.opacity(0.2)
					)
				}
				.foregroundColor(R.color.darkGrey.color)
				.padding(.horizontal, 20)
				.overlay(overlayView)
		}
	}

	@ViewBuilder
	private var textField: some View {
		TextField("", text: $text, onEditingChanged: {
			isEditing = $0
			if !$0 {
				validationResult = validator?()
			}
		})
	}

	@ViewBuilder
	private var overlayView: some View {
		ZStack {
			if showsValidation {
				HStack {
					Spacer()
					switch validationResult {
					case let .invalid(reason):
						HStack {
							StyledText(
								reason,
								font: R.font.karlaRegular(size: 13),
								color: R.color.errorRed.color
							)
							.padding(EdgeInsets(top: 2, leading: 4, bottom: 4, trailing: 2))
							.clipShape(Capsule())
							errorCrossView
								.padding(.trailing, 10)
						}
					case .valid:
						if showsValidation {
							HStack {
								StyledText(
									"Available",
									font: R.font.karlaRegular(size: 13),
									color: R.color.crybBlue.color
								)
								.padding(EdgeInsets(top: 2, leading: 4, bottom: 4, trailing: 2))
								.clipShape(Capsule())
								checkmarkView
									.padding(.trailing, 10)
							}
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
				startPoint: .top,
				endPoint: .bottom
			)
		}
	}

	private var checkmarkView: some View {
		R.image.checkmark.image
			.padding(5)
			.clipShape(Circle())
	}

	private var errorCrossView: some View {
		R.image.iconErrorCross.image
			.padding(5)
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

struct UserNameInputTextField_Previews: PreviewProvider {
	static var previews: some View {
		UserNameInputTextField(placeholder: "@Cryb", text: .constant(""), validationResult: .constant(.invalid("Must not empty")), showsValidation: .constant(false))
			.previewLayout(.sizeThatFits)
	}
}
