//
//  AppDelegate.swift
//  Cryb
//
//  Created by Thibault Gauche on 01/02/2022.
//

import AppCenter
import AppCenterAnalytics
import AppCenterCrashes
import Branch
import Combine
import Firebase
import UIKit
import StreamChat
import StreamChatUI
import GiphyUISDK
import IQKeyboardManagerSwift

//extension ChatClient {
//    static var shared: ChatClient!
//}
var Screen_id:Int = 0

class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
	static var orientationLock: UIInterfaceOrientationMask = .portrait
	static let appConfiguration = CrybAppConfiguration()
	static let deeplinkTokenPublisher = PassthroughSubject<String, Never>()

	func application(
		_ application: UIApplication,
		didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
	) -> Bool {
        window = UIWindow()
		ChatService.shared.start()
        IQKeyboardManager.shared.enable = true
		initBranch(launchOptions: launchOptions)
		initAppCenter()
		FirebaseApp.configure()
        Giphy.configure(apiKey: Self.appConfiguration.appGiphyAPIKey)
        if UserDefaultManager.shared.defaultCurrency == nil {
            UserDefaultManager.shared.defaultCurrency = CurrencyItem(currencyName: "USD", currencyKey: "usd", currencySymbol: "$")
        }
        UNUserNotificationCenter.current().delegate = UserNotificationController(navigationController: UINavigationController())
        window?.tintColor = .ArrowBlue
		return true
	}

	func application(
		_ application: UIApplication,
		supportedInterfaceOrientationsFor window: UIWindow?
	) -> UIInterfaceOrientationMask {
		Self.orientationLock
	}

	private func initAppCenter() {
		AppCenter.start(
			withAppSecret: Self.appConfiguration.appCenterSecret,
			services: [
				Analytics.self,
				Crashes.self
			]
		)
	}

	func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
		Branch.getInstance().application(app, open: url, options: options)
		return true
	}

	func application(_: UIApplication, continue userActivity: NSUserActivity, restorationHandler _: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
		Branch.getInstance().continue(userActivity)
		return true
	}
    
    func applicationWillTerminate(_ application: UIApplication) {
        ChatService.shared.disconectUser()
    }

	func initBranch(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
#if DEBUG || DEMO
		Branch.setUseTestBranchKey(true)
		BNCLogSetDisplayLevel(.all)
#endif
		Branch.getInstance().initSession(launchOptions: launchOptions) { params, error in
			print("⚡️ Got Branch deeplink params:")
			if let error = error {
				Logger.error("\(error)")
			}
//			print(params as? [String: AnyObject] ?? {})
			if let token = params?["$__token"] as? String {
				Self.deeplinkTokenPublisher.send(token)
			}
		}
	}
    
    //MARK: Push notification methods
    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        guard ChatService.shared.chatClient.currentUserId != nil else {
            log.warning("cannot add the device without connecting as user first, did you call connectUser")
            return
        }
        print("Push notifcaiton device token \(deviceToken.hex)\n")
        ChatService.shared.regsiterDevice(for: deviceToken)
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        log.error("\(#function) with error : \(error)")
    }
}
