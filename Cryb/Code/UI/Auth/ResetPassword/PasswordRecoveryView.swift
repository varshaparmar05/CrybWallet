//
//  ResetPasswordView.swift
//  Cryb
//
//  Created by Yagnik Suthar on 10/02/22.
//

import SwiftUI

struct PasswordRecoveryView: View {
	@Environment(\.presentationMode) private var presentationMode
	@StateObject var viewModel: PasswordRecoveryViewModel

	let onTapLogin: () -> Void

	init(userStore: UserStore, shouldResetPassword: Bool, token: String?, onTabLogin: @escaping () -> Void) {
		_viewModel = StateObject(wrappedValue: PasswordRecoveryViewModel(userStore: userStore, shouldResetPassword: shouldResetPassword, token: token))
		onTapLogin = onTabLogin
	}

	var body: some View {
		ZStack {
			ScrollView(.vertical) {
				VStack(spacing: 14) {
					closeButton
					inputTextFields
					bottomHintLabel
					actionButton
					bottomActionView
				}
				.padding(17)
			}
		}
		.overlay(
			ZStack {
				Color.black.opacity(0.5)
				ActivityIndicator(color: .white)
			}
			.ignoresSafeArea()
			.opacity(viewModel.isLoading ? 1 : 0)
		)
		.commonErrorPopup(isPresented: $viewModel.isErrorPresented, error: viewModel.error, dismissCallback: { viewModel.error = nil })
		.onReceive(viewModel.$popView, perform: { value in
			if value {
				self.presentationMode.wrappedValue.dismiss()
			}
		})
	}

	private var closeButton: some View {
		HStack {
			Spacer()
				.frame(maxWidth: .infinity)
			ImageButton(image: R.image.closeDark.image) {
				presentationMode.wrappedValue.dismiss()
			}
			.offset(x: 70, y: 0)
		}
	}

	@ViewBuilder
	private var inputTextFields: some View {
		switch viewModel.state {
		case .enterEmail, .confirmation:
			emailInputView
		case .passwordChange:
			newPasswordInputView
			confirmPasswordInputView
		}
	}

	private var emailInputView: some View {
		VStack(spacing: 100) {
			Spacer()
			InputTextField(
				headerTitle: "",
				placeholder: "Email address",
				text: $viewModel.email,
				validator: viewModel.validateEmail,
				validationResult: $viewModel.emailValidation
			)
			.textContentType(.emailAddress)
			.keyboardType(.emailAddress)
			.autocapitalization(.none)
			.disabled(viewModel.state != .enterEmail)
			.opacity(viewModel.state == .enterEmail ? 1 : 0.4)
		}
	}

	private var newPasswordInputView: some View {
		VStack(spacing: 100) {
			Spacer()
			InputTextField(
				headerTitle: "",
				placeholder: "New password",
				text: $viewModel.password,
				validator: viewModel.validatePassword,
				validationResult: $viewModel.passwordValidation,
				isSecure: true,
				showsHeader: false
			)
			.textContentType(.newPassword)
		}
	}

	private var confirmPasswordInputView: some View {
		InputTextField(
			headerTitle: "",
			placeholder: "Confirm password",
			text: $viewModel.passwordConfirmation,
			validator: viewModel.validatePasswordConfirmation,
			validationResult: $viewModel.confirmationPasswordValidation,
			isSecure: true,
			showsHeader: false
		)
		.textContentType(.password)
	}

	@ViewBuilder
	private var actionButton: some View {
		VStack(spacing: 100) {
			Spacer()
			switch viewModel.state {
			case .enterEmail:
				sendCodeButton
			case .confirmation:
				openEmailAppButton
			case .passwordChange:
				resetPasswordButton
			}
		}
	}

	private var sendCodeButton: some View {
		LargeCapsuleButton("Send Verification Code", style: .gradient) {
			resignFirstResponder()
			viewModel.sendCode()
		}
		.disabled(viewModel.emailValidation != .valid)
		.opacity(viewModel.emailValidation == .valid ? 1 : 0.4)
	}

	private var openEmailAppButton: some View {
		LargeCapsuleButton("Open Mail App", style: .gradient) {
			let mailURL = URL(string: "message://")!
			if UIApplication.shared.canOpenURL(mailURL) {
				UIApplication.shared.open(mailURL, options: [:], completionHandler: nil)
			}
		}
	}

	private var resetPasswordButton: some View {
		LargeCapsuleButton("Reset Password", style: .gradient) {
			resignFirstResponder()
			viewModel.changePassword()
		}
		.disabled(!viewModel.isReadyForPasswordChange)
		.opacity(viewModel.isReadyForPasswordChange ? 1 : 0.4)
	}

	private var bottomHintLabel: some View {
		let text: String
		switch viewModel.state {
		case .enterEmail:
			text = "Enter the email associated with your account."
		case .confirmation:
			text = "Open your mail app and follow the steps."
		case .passwordChange:
			text = "Enter your new password."
		}
		return StyledText(
			text,
			font: R.font.karlaBold(size: 13),
			color: R.color.crybBlue.color,
			kerning: 0.26,
			lineSpacing: 0.95
		)
	}

	@ViewBuilder
	private var bottomActionView: some View {
		switch viewModel.state {
		case .enterEmail:
			EmptyView()
		case .confirmation:
			resendBottomView
		case .passwordChange:
			loginBottomView
		}
	}

	private var resendBottomView: some View {
		HStack {
			StyledText(
				"Don’t see the email?",
				font: R.font.karlaRegular(size: 14),
				color: R.color.black.color,
				kerning: 0.28,
				lineSpacing: 0.79
			)

			SmallCapsuleButton("Resend", style: .gradient) {
				viewModel.sendCode()
			}
		}
		.disabled(!viewModel.canResend)
		.opacity(viewModel.canResend ? 1 : 0.4)
		.padding(.top, 20)
	}

	private var loginBottomView: some View {
		HStack {
			StyledText(
				"Already have an account?",
				font: R.font.karlaRegular(size: 14),
				color: R.color.black.color,
				kerning: 0.28,
				lineSpacing: 0.79
			)

			SmallCapsuleButton("Login", style: .gradient) {
				onTapLogin()
			}
		}
		.padding(.top, 20)
	}

	private func resignFirstResponder() {
		UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
	}
}
