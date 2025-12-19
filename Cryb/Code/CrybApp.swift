//
//  CrybApp.swift
//  Cryb
//
//  Created by Thibault Gauche on 01/02/2022.
//

import Branch
import PartialSheet
import SwiftUI

@main
struct CrybApp: App {
	@StateObject var viewModel: RootViewModel = {
		let store = AppStore(appConfiguration: AppDelegate.appConfiguration)
		return RootViewModel(appStore: store)
	}()

	let sheetManager: PartialSheetManager = .init()

	@UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

	var body: some Scene {
		WindowGroup {
			ContentView(rootViewModel: viewModel)
				.onOpenURL(perform: { url in
					Branch.getInstance().handleDeepLink(url)
				})
				.preferredColorScheme(.light)
				.environmentObject(sheetManager)
		}
	}
}
