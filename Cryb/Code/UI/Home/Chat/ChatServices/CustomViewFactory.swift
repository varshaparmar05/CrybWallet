//
//  CustomViewFactory.swift
//  Cryb
//
//  Created by Sacha on 25/02/2022.
//

import Foundation
import StreamChat
import StreamChatSwiftUI
import SwiftUI

class CustomFactory: ViewFactory {
	@Injected(\.chatClient) public var chatClient

	private init() {}

	public static let shared = CustomFactory()

	var onSend: () -> Void = {}

	func makeChannelHeaderViewModifier(for channel: ChatChannel) -> some ChatChannelHeaderViewModifier {
        CustomChannelModifier(channel: channel)
	}

	public func makeMessageContainerView(
		channel: ChatChannel,
		message: ChatMessage,
		width: CGFloat?,
		showsAllInfo: Bool,
		isInThread: Bool,
		scrolledId: Binding<String?>,
		quotedMessage: Binding<ChatMessage?>,
		onLongPress: @escaping (MessageDisplayInfo) -> Void,
		isLast: Bool
	) -> some View {
		CustomMessageContainerView(
			avatarURL: message.author.crybAvatarUrl,
			authorName: message.author.crybUsername,
			createdAt: message.createdAt,
			message: message.text,
			numberOfLikes: message.reactionCounts[MessageReactionType(rawValue: "love")] ?? 0,
			tap: {}
		)

	}

	func makeLeadingComposerView(state: Binding<PickerTypeState>, channelConfig: ChannelConfig?) -> some View {
		EmptyView()
	}

	func makeComposerInputView(
		text: Binding<String>,
		selectedRangeLocation: Binding<Int>,
		command: Binding<ComposerCommand?>,
		addedAssets: [AddedAsset],
		addedFileURLs: [URL],
		addedCustomAttachments: [CustomAttachment],
		quotedMessage: Binding<ChatMessage?>,
		maxMessageLength: Int?,
		cooldownDuration: Int,
		onCustomAttachmentTap: @escaping (CustomAttachment) -> Void,
		shouldScroll: Bool, removeAttachmentWithId: @escaping (String) -> Void
	) -> some View {
		CustomInputView(text: text)
	}

	func makeTrailingComposerView(enabled: Bool, cooldownDuration: Int, onTap: @escaping () -> Void) -> some View {
		CustomChatSendButton(isEnabled: enabled, onTap: { [weak self] in
			self?.onSend()
			onTap()
		})
	}
}
