//
//  CommunityGuidelinesViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 04/03/2022.
//

import Foundation
import UIKit

final class AdminGuidelinesViewModel: ObservableObject {
	private let store: CommunityStore

	var textManager: TextStyleManager

	@Published var community: Community
	@Published var guidelines: NSAttributedString {
		willSet {
			if newValue != guidelines {
				guidelines = newValue
			}
		}
	}

	init(community: Community, communityStore: CommunityStore) {
		self.community = community
		store = communityStore

		textManager = TextStyleManager(text: community.guidelines)
		guidelines = textManager.nsString
		textManager.$nsString
			.assign(to: &$guidelines)
	}

	func saveGuidelines(onSuccess: @escaping (() -> Void)) {
		store.updateCommunityGuidelines(id: community.id, guidelines: textManager.nsString.asHtml ?? textManager.nsString.string) { [weak self] in
			self?.logSavedGuidelines()
			onSuccess()
		}
	}

	func changeStyle(style: TextStyleType) {
		textManager.changeStyle(style)
	}

	private func logSavedGuidelines() {
		Tracker.shared.logCommunityEvent("guidelines_saved", community: community)
	}
}
