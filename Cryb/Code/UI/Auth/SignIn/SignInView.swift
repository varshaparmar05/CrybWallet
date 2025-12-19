//
//  SignInView.swift
//  Cryb
//
//  Created by Yagnik Suthar on 08/02/22.
//

import SwiftUI

struct SignInView: View {
	@Environment(\.presentationMode) private var presentationMode
	@StateObject var viewModel: SignInViewModel
	@Binding var isSignInPresented: Bool
	@Binding var isPasswordRecoveryPresented: Bool

	init(userStore: UserStore, isSignInPresented: Binding<Bool>, isPasswordRecoveryPresented: Binding<Bool>) {
		_viewModel = StateObject(wrappedValue: SignInViewModel(userStore: userStore))
		_isSignInPresented = isSignInPresented
		_isPasswordRecoveryPresented = isPasswordRecoveryPresented
	}

	var body: some View {
		ZStack {
			ScrollView(.vertical) {
				VStack(spacing: 14) {
					closeButton
					Spacer()
					inputTextFieldsView
					resetPasswordView
					Spacer()
					signInButton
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
		.animation(.default)
		.commonErrorPopup(isPresented: $viewModel.isErrorPresented, error: viewModel.error, dismissCallback: { viewModel.error = nil })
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
	private var inputTextFieldsView: some View {
		InputTextField(
			headerTitle: SignInField.email.placeHolderText,
			placeholder: SignInField.email.placeHolderText,
			text: $viewModel.email,
			validator: viewModel.validateEmail,
			validationResult: $viewModel.emailValidation
		)
		.textContentType(.emailAddress)
		.keyboardType(.emailAddress)
		.autocapitalization(.none)

		InputTextField(
			headerTitle: SignInField.password.placeHolderText,
			placeholder: SignInField.password.placeHolderText,
			text: $viewModel.password,
			validator: viewModel.validatePassword,
			validationResult: $viewModel.passwordValidation,
			isSecure: true
		)
		.textContentType(.password)
	}

	private var signInButton: some View {
		VStack {
			Spacer()
			LargeCapsuleButton("Sign In", style: .gradient) {
				resignFirstResponder()
				viewModel.submit()
			}
			.disabled(!viewModel.isFormValid)
			.opacity(viewModel.isFormValid ? 1 : 0.4)
		}
	}

	private var resetPasswordView: some View {
		Button {
			isPasswordRecoveryPresented = true
			isSignInPresented = false
		} label: {
			Text("Forgot your password?")
				.font(R.font.karlaRegular(size: 13)?.asFont)
				.foregroundColor(R.color.black.color)
				.kerning(0.26)
				.lineSpacing(0.79)
				.frame(maxWidth: .infinity, alignment: .leading)
				.padding(.leading, 10)
		}
	}

	private func resignFirstResponder() {
		UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
	}
}

enum SignInField: Hashable, CaseIterable {
	case email, password

	var placeHolderText: String {
		switch self {
		case .email:
			return "Email Address"
		case .password:
			return "Password"
		}
	}
}
