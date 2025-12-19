//
//  SignUpVIew.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 21/03/2022.
//

import SwiftUI

struct SignUpView: View {
	@StateObject private var viewModel: SignUpViewModel
	@State private var photoSource: UIImagePickerController.SourceType = .photoLibrary
	@State private var newImage: UIImage?
	@Binding private var showSignUp: Bool
	let onTapSignUp: () -> Void
	let onTapSignIn: () -> Void

	init(userStore: UserStore, showSignUp: Binding<Bool>, onTapSignUp: @escaping () -> Void, onTapSignIn: @escaping () -> Void) {
		_viewModel = StateObject(wrappedValue: SignUpViewModel(userStore: userStore, onSignUp: onTapSignUp))
		_showSignUp = showSignUp
		self.onTapSignUp = onTapSignUp
		self.onTapSignIn = onTapSignIn
	}

	var body: some View {
		VStack {
			ScrollView(.vertical) {
				VStack(spacing: 14) {
					closeButton
					Spacer()
					inputTextFieldsView
					loginBottomView
					signUpButton
				}
				.padding(17)
				.animation(.default)
			}
			Spacer()
		}
		.overlay(
			ZStack {
				Color.black.opacity(0.5)
				ActivityIndicator(color: .black)
			}
			.ignoresSafeArea()
			.opacity(viewModel.isLoading ? 1 : 0)
		)
		.commonErrorPopup(isPresented: $viewModel.isErrorPresented, error: viewModel.error)
		.navigationBarHidden(true)
	}

	private var closeButton: some View {
		HStack {
			Spacer()
				.frame(maxWidth: .infinity)
			ImageButton(image: R.image.closeDark.image) {
				showSignUp = false
			}
			.offset(x: 70, y: 0)
		}
	}

	@ViewBuilder
	private var inputTextFieldsView: some View {
		InputTextField(
			headerTitle: SignUpField.fullName.placeHolderText,
			placeholder: SignUpField.fullName.placeHolderText,
			text: $viewModel.firstName,
			validator: viewModel.validateFirstName,
			validationResult: $viewModel.firstNameValidation
		)
		.textContentType(.givenName)
		.autocapitalization(.none)

		InputTextField(
			headerTitle: SignUpField.email.placeHolderText,
			placeholder: SignUpField.email.placeHolderText,
			text: $viewModel.email,
			validator: viewModel.validateEmail,
			validationResult: $viewModel.emailValidation
		)
		.textContentType(.emailAddress)
		.keyboardType(.emailAddress)
		.autocapitalization(.none)

		InputTextField(
			headerTitle: SignUpField.password.placeHolderText,
			placeholder: SignUpField.password.placeHolderText,
			text: $viewModel.password,
			validator: viewModel.validatePassword,
			validationResult: $viewModel.passwordValidation,
			isSecure: true
		)
		.textContentType(.newPassword)
	}

	private var signUpButton: some View {
		VStack(spacing: 20) {
			Spacer()
			LargeCapsuleButton("Sign up", style: .gradient) {
				resignFirstResponder()
				viewModel.submit()
			}
			.disabled(!viewModel.isFormValid)
			.opacity(viewModel.isFormValid ? 1 : 0.4)
		}
	}

	private var loginBottomView: some View {
		HStack {
			Button {
				onTapSignIn()
			} label: {
				StyledText(
					"Already have an account?",
					font: R.font.karlaRegular(size: 14),
					color: R.color.black.color,
					kerning: 0.28,
					lineSpacing: 0.79
				)
				.padding(.leading, 10)
			}
			Spacer()
		}
	}

	private func resignFirstResponder() {
		UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
	}
}

enum SignUpField: Hashable, CaseIterable {
	case fullName, email, password, confirmPassword

	var placeHolderText: String {
		switch self {
		case .fullName:
			return "Full Name"
		case .email:
			return "Email Address"
		case .password:
			return "Password"
		case .confirmPassword:
			return "Confirm Password"
		}
	}
}

enum UserNameField: Hashable, CaseIterable {
	case userName

	var placeHolderText: String {
		switch self {
		case .userName:
			return "@Cryb"
		}
	}

	var HeaderText: String {
		switch self {
		case .userName:
			return "Display Name"
		}
	}
}
