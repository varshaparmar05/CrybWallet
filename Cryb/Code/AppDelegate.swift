//
//  AppDelegate.swift
//  Cryb
//
//  Created by Thibault Gauche on 01/02/2022.
//

import AppCenter
import AppCenterAnalytics
import AppCenterCrashes
import Combine
import UIKit

class AppDelegate: UIResponder, UIApplicationDelegate {
	static var orientationLock: UIInterfaceOrientationMask = .portrait

	func application(
		_ application: UIApplication,
		didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
	) -> Bool {
		AppCenter.start(
			withAppSecret: "61c1ee3a-a97b-4013-abaa-fe662e057103",
			services: [
				Analytics.self,
				Crashes.self
			]
		)
		return true
	}

	func application(
		_ application: UIApplication,
		supportedInterfaceOrientationsFor window: UIWindow?
	) -> UIInterfaceOrientationMask {
		Self.orientationLock
	}
}
