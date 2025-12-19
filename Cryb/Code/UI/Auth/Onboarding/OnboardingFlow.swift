//
//  OnboardingFlow.swift
//  Cryb
//
//  Created by Sacha on 10/03/2022.
//

import SwiftUI

struct OnBoardingFlow: View {
	@Environment(\.scenePhase) private var scenePhase

	private let userStore: UserStore

	@State private var isSignUpPresented: Bool = false
	@State private var isPasswordRecoveryPresented: Bool = false
	private var isSignInPresented: Binding<Bool>

	init(userStore: UserStore, isSignInPresented: Binding<Bool>) {
		self.userStore = userStore
		self.isSignInPresented = isSignInPresented
	}

	var body: some View {
		OnboardingView(
			isSignUpPresented: $isSignUpPresented,
			isSignInPresented: isSignInPresented
		)
		.fullScreenCover(isPresented: $isSignUpPresented) {
			SignUpFlow(userStore: userStore, showSignUp: $isSignUpPresented, isSignInPresented: isSignInPresented)
				.fullScreenCover(isPresented: isSignInPresented) {
					signInView
				}
		}
		.fullScreenCover(isPresented: isSignInPresented) {
			signInView
		}
		.fullScreenCover(isPresented: $isPasswordRecoveryPresented) {
			passwordRecoveryView
		}
	}

	var signInView: some View {
		SignInView(userStore: userStore, isSignInPresented: isSignInPresented, isPasswordRecoveryPresented: $isPasswordRecoveryPresented)
	}

	var passwordRecoveryView: some View {
		PasswordRecoveryView(userStore: userStore, shouldResetPassword: false, token: nil) {
			isSignInPresented.wrappedValue = true
		}
	}
}
