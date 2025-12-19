//
//  AdminEditInfoViewModel.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 25/03/2022.
//

import Foundation
import UIKit

final class AdminEditInfoViewModel: ObservableObject {
	private var store: CommunityStore
	private var community: Community

	var info: Info?

	@Published var state: State = .info
	@Published var title: String
	@Published var content: NSAttributedString {
		willSet {
			if newValue != content {
				content = newValue
			}
		}
	}

	var textManager: TextStyleManager

	init(info: Info?, community: Community, communityStore: CommunityStore) {
		self.info = info
		self.community = community

		title = info?.title ?? ""
		store = communityStore

		textManager = TextStyleManager(text: info?.body)
		content = textManager.nsString
		textManager.$nsString
			.assign(to: &$content)

		getInfoDetails()
	}

	private func getInfoDetails() {
		if let id = info?.id {
			state = .loading
			store.getKeyInfoPageDetails(communityId: community.id, infoId: id, onSuccess: { [weak self] info in
				self?.info = info
				self?.textManager.nsString = info.body?.asAttributedString ?? NSAttributedString()
				self?.state = .info
			})
		}
	}

	func saveInfo(onSaved: @escaping () -> Void) {
		if info == nil {
			createInfo(onSaved: onSaved)
		} else {
			updateInfo(onSaved: onSaved)
		}
	}

	private func createInfo(onSaved: @escaping () -> Void) {
		store.createKeyInfoPage(communityId: community.id, title: title, body: content.asHtml ?? "", onSuccess: { [weak self] info in
			self?.logCreateInfoPage(info: info)
			onSaved()
		})
	}

	private func updateInfo(onSaved: @escaping () -> Void) {
		if let id = info?.id {
			store.updateKeyInfoPage(communityId: community.id, infoId: id, title: title, body: content.asHtml ?? "", onSuccess: { info in
				onSaved()
			})
		}
	}

	func deleteInfo(onSuccess: @escaping () -> Void) {
		if let info = info {
			store.deleteKeyInfoPage(communityId: community.id, infoId: info.id, onSuccess: onSuccess)
			Tracker.shared.logInfoEvent("key_info_pg_archived", community: community, info: info)
		}
	}

	func changeStyle(style: TextStyleType) {
		textManager.changeStyle(style)
	}

	private func logCreateInfoPage(info: Info) {
		Tracker.shared.logInfoEvent("key_info_pg_created", community: community, info: info)
	}

	enum State {
		case loading, info
	}
}
