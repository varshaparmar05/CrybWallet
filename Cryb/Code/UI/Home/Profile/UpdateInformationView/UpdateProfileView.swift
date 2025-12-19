//
//  UpdateProfileView.swift
//  Cryb
//
//  Created by Yagnik Suthar on 21/02/22.
//

import SwiftUI

struct UpdateProfileView: View {
	@Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
	@StateObject var viewModel: UpdateProfileViewModel

	@ObservedObject var profileViewModel: ProfileViewModel
	@Binding var showNavigation: Bool
	var updateStage: ProfileUpdateState

	init(profileViewModel: ProfileViewModel, updateStage: ProfileUpdateState, showNavigation: Binding<Bool>) {
		self.profileViewModel = profileViewModel
		_viewModel = StateObject(wrappedValue: UpdateProfileViewModel(userStore: profileViewModel.userStore))
		_showNavigation = showNavigation
		self.updateStage = updateStage
	}

	var body: some View {
		ZStack {
			ScrollView(.vertical) {
				VStack(spacing: 14) {
					inputTextFields
					bottomHintLabel
					actionButton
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
		.commonErrorPopup(isPresented: $viewModel.isUserNameErrorPresented, error: viewModel.errorUserName, dismissCallback: { viewModel.errorUserName = nil })
		.commonErrorPopup(isPresented: $viewModel.isPasswordErrorPresented, error: viewModel.errorPassword, dismissCallback: { viewModel.errorPassword = nil })
		.commonErrorPopup(isPresented: $viewModel.isErrorPresented, error: viewModel.errorChangePassword, dismissCallback: { viewModel.errorChangePassword = nil })
		.navigationBarTitleDisplayMode(.inline)
		.navigationTitle(updateStage.navTitle)
		.navigationBarBackButtonHidden(true)
		.navigationBarItems(leading: Button(action: {
			self.presentationMode.wrappedValue.dismiss()
		}, label: {
			R.image.backArrow.image
		}))
		.onReceive(viewModel.$popView, perform: { value in
			if value {
				self.presentationMode.wrappedValue.dismiss()
			}
		})
		.onReceive(viewModel.$user, perform: { user in
			if let updatedUser = user {
				profileViewModel.user = updatedUser
			}
		})
		.onAppear {
			withAnimation {
				self.showNavigation = false
			}
		}
		.onDisappear {
			withAnimation {
				self.showNavigation = true
			}
		}
	}

	@ViewBuilder
	private var inputTextFields: some View {
		switch updateStage {
		case .displayName:
			userNameInputView
		case .fullName:
			fullNameInputView
		case .email:
			emailInputView
		case .password:
			newPasswordInputView
		}
	}

	private var userNameInputView: some View {
		VStack(spacing: 100) {
			Spacer()
			UserNameInputTextField(
				placeholder: UserNameField.userName.placeHolderText,
				text: $viewModel.userName,
				validator: viewModel.validateUserName,
				validationResult: $viewModel.userNameValidation,
				showsValidation: $viewModel.showsValidation
			)
			.textContentType(.givenName)
		}
	}

	private var fullNameInputView: some View {
		VStack(spacing: 100) {
			Spacer()
			InputTextField(
				headerTitle: SignUpField.fullName.placeHolderText,
				placeholder: SignUpField.fullName.placeHolderText,
				text: $viewModel.firstName,
				validator: viewModel.validateFirstName,
				validationResult: $viewModel.firstNameValidation,
				showsHeader: false
			)
			.textContentType(.givenName)
			.autocapitalization(.none)
		}
	}

	private var emailInputView: some View {
		VStack(spacing: 100) {
			Spacer()
			VStack(spacing: 12) {
				InputTextField(
					headerTitle: "",
					placeholder: "New Email",
					text: $viewModel.email,
					validator: viewModel.validateEmail,
					validationResult: $viewModel.emailValidation,
					showsHeader: false
				)
				.textContentType(.emailAddress)
				.keyboardType(.emailAddress)
				.autocapitalization(.none)

				InputTextField(
					headerTitle: "",
					placeholder: "Confirm Email",
					text: $viewModel.email,
					validator: viewModel.validateEmail,
					validationResult: $viewModel.emailValidation,
					showsHeader: false
				)
				.textContentType(.emailAddress)
				.keyboardType(.emailAddress)
				.autocapitalization(.none)
			}
		}
	}

	private var newPasswordInputView: some View {
		VStack(spacing: 100) {
			Spacer()
			VStack(spacing: 12) {
				InputTextField(
					headerTitle: "",
					placeholder: "Old password",
					text: $viewModel.oldPassword,
					validator: viewModel.validateOldPassword,
					validationResult: $viewModel.oldPasswordValidation,
					isSecure: true,
					showsHeader: false
				)
				.textContentType(.password)

				InputTextField(
					headerTitle: "",
					placeholder: "New password",
					text: $viewModel.newPassword,
					validator: viewModel.validateNewPassword,
					validationResult: $viewModel.newPasswordValidation,
					isSecure: true,
					showsHeader: false
				)
				.textContentType(.newPassword)

				InputTextField(
					headerTitle: "",
					placeholder: "Confirm password",
					text: $viewModel.passwordConfirmation,
					validator: viewModel.validatePasswordConfirmation,
					validationResult: $viewModel.confirmationPasswordValidation,
					isSecure: true,
					showsHeader: false
				)
				.textContentType(.newPassword)
			}
		}
	}

	@ViewBuilder
	private var actionButton: some View {
		VStack(spacing: 100) {
			Spacer()
			switch updateStage {
			case .displayName:
				updateUsernameButton
			case .fullName:
				updateFullNameButton
			case .email:
				updateEmailButton
			case .password:
				resetPasswordButton
			}
		}
	}

	private var bottomHintLabel: some View {
		let text: String
		switch updateStage {
		case .displayName:
			text = "Enter your new display name."
		case .fullName:
			text = "Update your full name."
		case .email:
			text = "Enter your new email."
		case .password:
			text = "Enter your new password."
		}
		return StyledText(
			text,
			font: R.font.karlaBold(size: 13),
			color: R.color.crybBlue.color
		)
	}

	private var updateUsernameButton: some View {
		LargeCapsuleButton("Update Display Name", style: .gradient) {
			resignFirstResponder()
			viewModel.submitForUpdateUserProfile()
		}
		.disabled(viewModel.userNameValidation != .valid)
		.opacity(viewModel.userNameValidation == .valid ? 1 : 0.4)
	}

	private var updateFullNameButton: some View {
		LargeCapsuleButton("Update Full Name", style: .gradient) {
			resignFirstResponder()
			viewModel.submitForUpdateUserProfile()
		}
		.disabled(viewModel.firstNameValidation != .valid)
		.opacity(viewModel.firstNameValidation == .valid ? 1 : 0.4)
	}

	private var updateEmailButton: some View {
		LargeCapsuleButton("Update Email", style: .gradient) {
			resignFirstResponder()
			// FIXME:
			// update email API in future
		}
		.disabled(viewModel.emailValidation != .valid)
		.opacity(viewModel.emailValidation == .valid ? 1 : 0.4)
	}

	private var resetPasswordButton: some View {
		LargeCapsuleButton("Reset Password", style: .gradient) {
			resignFirstResponder()
			viewModel.submitForResetPassword()
		}
		.disabled(!viewModel.isReadyForPasswordChange)
		.opacity(viewModel.isReadyForPasswordChange ? 1 : 0.4)
	}

	private func resignFirstResponder() {
		UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
	}
}

// struct UpdateProfileView_Previews: PreviewProvider {
//    static var previews: some View {
//			UpdateProfileView(updateStage: .displayName)
//    }
// }
