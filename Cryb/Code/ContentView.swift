//
//  ContentView.swift
//  Cryb
//
//  Created by Thibault Gauche on 01/02/2022.
//

import SwiftUI

struct ContentView: View {
	@ObservedObject var rootViewModel: RootViewModel
	@State private var isPasswordRecoveryPresented: Bool = false
	@State private var isSignInPresented: Bool = false

	var body: some View {
		VStack {
			switch rootViewModel.viewState {
			case .loggedIn:
				HomeFlow(userStore: rootViewModel.userStore, communityStore: rootViewModel.communityStore, channelRepository: rootViewModel.channelRepo)
			case .loggedOut:
				OnBoardingFlow(userStore: rootViewModel.userStore, isSignInPresented: $isSignInPresented)
			case .loading:
				SplashScreen()
			}
		}
		.transition(.fade)
		.fullScreenCover(isPresented: $isPasswordRecoveryPresented) {
			PasswordRecoveryView(userStore: rootViewModel.userStore, shouldResetPassword: true, token: rootViewModel.passwordResetToken) {
				isPasswordRecoveryPresented = false
				isSignInPresented = true
			}
			.onAppear {
				rootViewModel.logout()
				isSignInPresented = false
			}
		}
		.onOpenURL { url in
			if url.pathComponents.contains(where: { $0 == "reset-password" }) {
				rootViewModel.passwordResetToken = url.pathComponents.last
				isPasswordRecoveryPresented = true
				isSignInPresented = false
			}
		}
	}
}
