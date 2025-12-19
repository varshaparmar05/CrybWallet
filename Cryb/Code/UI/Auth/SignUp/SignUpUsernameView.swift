//
//  SignUpAvatarView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 21/03/2022.
//

import SwiftUI

struct SignUpUsernameView: View {
	@StateObject private var viewModel: SignUpUsernameViewModel
	@State private var showImagePicker = false
	@Binding private var showSignUp: Bool

	init(userStore: UserStore, showSignUp: Binding<Bool>) {
		_viewModel = StateObject(wrappedValue: SignUpUsernameViewModel(userStore: userStore))
		_showSignUp = showSignUp
	}

	var body: some View {
		SignUpUsernameContentView(
			userName: $viewModel.userName,
			validateUserName: viewModel.validateUserName,
			userNameValidation: $viewModel.userNameValidation,
			showImagePicker: $showImagePicker,
			newPhoto: $viewModel.newPhoto,
			isFormValidForUserName: viewModel.isFormValidForUserName,
			isLoading: viewModel.isLoading,
			isUserNameErrorPresented: $viewModel.isUserNameErrorPresented,
			error: viewModel.errorUserName,
			showSignUp: $showSignUp
		) {
			viewModel.save()
		}
		.sheet(isPresented: $showImagePicker, onDismiss: {
			viewModel.imageUpdated()
		}, content: {
			ImagePicker(isPresented: $showImagePicker, image: $viewModel.newPhoto)
		})
	}
}

struct SignUpUsernameContentView: View {
	@Binding var userName: String
	let validateUserName: () -> ValidationResult
	@Binding var userNameValidation: ValidationResult?
	@Binding var showImagePicker: Bool
	@Binding var newPhoto: UIImage?
	let isFormValidForUserName: Bool
	let isLoading: Bool
	@Binding var isUserNameErrorPresented: Bool
	let error: UserNameError?
	@Binding var showSignUp: Bool
	let onTapSave: () -> Void

	var body: some View {
		VStack(spacing: 0) {
			profileWithUserName
			inputTextFieldsViewForUpdateUserInfo
			Spacer()
			saveButton
		}
		.padding(.horizontal, 20)
		.padding(.top, 40)
		.overlay(
			ZStack {
				Color.black.opacity(0.5)
				ActivityIndicator(color: .black)
			}
			.ignoresSafeArea()
			.opacity(isLoading ? 1 : 0)
		)
		.commonErrorPopup(isPresented: $isUserNameErrorPresented, error: error)
		.navigationBarBackButtonHidden(true)
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItemGroup(placement: .navigationBarLeading) {
				Button(action: {
					withAnimation {
						showSignUp = false
					}
				}, label: {
					R.image.backArrow.image
				})
			}
			ToolbarItemGroup(placement: .navigationBarTrailing) {
				ImageButton(image: R.image.closeDark.image) {
					showSignUp = false
				}
			}
		}
	}

	private var profileWithUserName: some View {
		VStack(spacing: 15) {
			profileView
			Button { showImagePicker = true } label: {
				StyledText(
					"Choose Avatar",
					font: R.font.karlaRegular(size: 14),
					color: R.color.black.color
				)
				.padding(.vertical, 10)
				.padding(.horizontal, 15)
				.background(Capsule().stroke(R.color.userNameBorderColor.color, lineWidth: 2))
				.clipShape(Capsule())
			}
		}
	}

	private var profileView: some View {
		ZStack(alignment: .topTrailing) {
			UserProfileView(name: userName, uiImage: newPhoto, radius: 110)
			Button { showImagePicker = true } label: {
				ZStack {
					R.image.iconEdit.image
				}
				.clipShape(Circle())
			}
			.frame(width: 34, height: 34, alignment: .center)
		}
	}

	@ViewBuilder
	private var inputTextFieldsViewForUpdateUserInfo: some View {
		InputTextField(
			headerTitle: UserNameField.userName.HeaderText,
			placeholder: UserNameField.userName.placeHolderText,
			text: $userName,
			validator: validateUserName,
			validationResult: $userNameValidation
		)
		.textContentType(.givenName)
	}

	private var saveButton: some View {
		LargeCapsuleButton("Save", style: .gradient) {
			onTapSave()
			resignFirstResponder()
		}
		.disabled(!isFormValidForUserName)
		.opacity(isFormValidForUserName ? 1 : 0.4)
	}

	private func resignFirstResponder() {
		UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
	}
}

struct SignUpUsernameContentView_Previews: PreviewProvider {
	static var previews: some View {
		SignUpUsernameContentView(
			userName: .constant(""),
			validateUserName: { .valid },
			userNameValidation: .constant(.valid),
			showImagePicker: .constant(false),
			newPhoto: .constant(nil),
			isFormValidForUserName: false,
			isLoading: false,
			isUserNameErrorPresented: .constant(false),
			error: nil,
			showSignUp: .constant(true),
			onTapSave: {}
		)
	}
}
