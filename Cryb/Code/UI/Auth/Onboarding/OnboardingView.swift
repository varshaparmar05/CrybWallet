//
//  OnboardingView.swift
//  Cryb
//
//  Created by Yagnik Suthar on 03/02/22.
//

import SwiftUI

struct OnboardingView: View {
	@Binding var isSignUpPresented: Bool
	@Binding var isSignInPresented: Bool

	var body: some View {
		VStack {
			Spacer()
			VStack {
				StyledText(
					"The home for your".uppercased(),
					font: R.font.karlaBold(size: 29),
					color: .black,
					kerning: 0,
					style: .regular
				)
				StyledText(
					"crypto community.".uppercased(),
					font: R.font.karlaBold(size: 29),
					kerning: 0,
					style: .gradient
				)
			}
			Spacer()
			VStack(spacing: 10) {
				LargeCapsuleButton("Get Started", style: .gradient) {
					isSignUpPresented.toggle()
				}
				.padding(.horizontal, 20)
				LargeCapsuleButton("Sign In", textStyle: .gradient) {
					isSignInPresented.toggle()
				}
			}
		}
	}
}
