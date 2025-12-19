//
//  Samples.swift
//  Cryb
//
//  Created by Yagnik Suthar on 07/02/22.
//

import Foundation

protocol SampleProvider {
	static var sample: Self { get }
}

// extension User: SampleProvider {
//	static var sample: User {
//		User(
//			id: "1",
//			firstname: "Tester",
//			lastname: "Testing",
//			email: "test@test.com",
//			username: "tester_user",
//			hasAnsweredSurvey: nil,
//			avatarUrl: nil
//		)
//	}
// }

// extension OnboardingViewModel: SampleProvider {
//	static var sample: OnboardingViewModel {
//        RootComponent(appConfiguration: CrybAppConfiguration()).onBoardingComponent.viewmo
//	}
// }
//
// extension SignUpViewModel: SampleProvider {
//	static var sample: SignUpViewModel {
//		OnboardingViewModel.sample.signUpViewModel
//	}
// }

// extension SignInViewModel: SampleProvider {
//	static var sample: SignInViewModel {
//		OnboardingViewModel.sample.signInViewModel
//	}
// }
