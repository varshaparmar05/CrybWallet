//
//  Refreshing.swift
//  Cryb
//
//  Created by Yagnik Suthar on 07/02/22.
//

import Foundation
import SwiftUI

protocol Refreshing {
	@available(iOS 15.0.0, *)
	func refreshAsync() async
	func refresh(completion: @escaping () -> Void)
}

struct RefreshingModifier<T: Refreshing>: ViewModifier {
	let refreshing: T
	let isRefreshing: Binding<Bool>
	let completion: (() -> Void)?

	func body(content: Content) -> some View {
		if #available(iOS 15.0, *) {
			content.refreshable {
				await refreshing.refreshAsync()
			}
		} else {
			content.pullToRefresh(isShowing: isRefreshing) {
				refreshing.refresh(completion: completion ?? {})
			}
		}
	}
}

extension Refreshing {
	@available(iOS 15.0.0, *)
	func refreshAsync() async {
		await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
			refresh {
				continuation.resume(returning: ())
			}
		}
	}
}
