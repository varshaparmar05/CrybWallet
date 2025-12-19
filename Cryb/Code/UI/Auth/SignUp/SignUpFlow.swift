//
//  SignUpView.swift
//  Cryb
//
//  Created by Yagnik Suthar on 08/02/22..
//

import Combine
import SwiftUI

struct SignUpFlow: View {
	let userStore: UserStore
	@Binding var showSignUp: Bool
	@Binding var isSignInPresented: Bool

	@State private var showUserNameView: Bool = false

	var body: some View {
		NavigationView {
			VStack {
				SignUpView(userStore: userStore, showSignUp: $showSignUp, onTapSignUp: {
					showUserNameView = true
				}, onTapSignIn: {
					isSignInPresented = true
				})

				NavigationLink(isActive: $showUserNameView, destination: {
					SignUpUsernameView(userStore: userStore, showSignUp: $showSignUp)
				}, label: { EmptyView() })
			}
		}
		.navigationViewStyle(StackNavigationViewStyle())
	}
}
