//
//  CustomMessageContainerView2.swift
//  Cryb
//
//  Created by Sacha on 25/02/2022.
//

import AVKit
import Nuke
import NukeUI
import StreamChat
import StreamChatSwiftUI
import SwiftUI

struct CustomMessageContainerView2<Factory: ViewFactory>: View {
	@Injected(\.fonts) private var fonts
	@Injected(\.colors) private var colors
	@Injected(\.images) private var images
	@Injected(\.chatClient) private var chatClient
	@Injected(\.utils) private var utils

	var factory: Factory
	let channel: ChatChannel
	let message: ChatMessage
	var width: CGFloat?
	var showsAllInfo: Bool
	var isInThread: Bool
	var isLast: Bool
	@Binding var scrolledId: String?
	@Binding var quotedMessage: ChatMessage?
	var onLongPress: (MessageDisplayInfo) -> Void

	@State private var frame: CGRect = .zero
	@State private var computeFrame = false
	@State private var offsetX: CGFloat = 0
	@GestureState private var offset: CGSize = .zero

	private let replyThreshold: CGFloat = 60
	private let paddingValue: CGFloat = 8

	var body: some View {
		HStack(alignment: .bottom) {
			if message.type == .system {
				factory.makeSystemMessageView(message: message)
			} else {
				if message.isSentByCurrentUser {
					MessageSpacer2(spacerWidth: spacerWidth)
				} else {
//										if messageListConfig.messageDisplayOptions.showAvatars {
//												if showsAllInfo {

//					factory.makeMessageAvatarView(for: message.author)
//												} else {
//														Color.clear
//																.frame(width: CGSize.messageAvatarSize.width)
//												}
//										}
				}

				if offsetX > 0 {
					VStack {
						Image(uiImage: images.messageActionInlineReply)
						Spacer()
					}
					.padding(.horizontal)
				}

				VStack(alignment: message.isSentByCurrentUser ? .trailing : .leading) {
					if isMessagePinned {
						MessagePinDetailsView2(
							message: message,
							reactionsShown: reactionsShown
						)
					}

					MessageView2(
						factory: factory,
						message: message,
						contentWidth: contentWidth,
						isFirst: showsAllInfo,
						scrolledId: $scrolledId
					)
					Text("Test")
						.overlay(
							reactionsShown ?
								factory.makeMessageReactionView(
									message: message,
									onTapGesture: {
										handleGestureForMessage(showsMessageActions: false)
									},
									onLongPressGesture: {
										handleGestureForMessage(showsMessageActions: false)
									}
								)
								: nil
						)
						.background(
							GeometryReader { proxy in
								Rectangle().fill(Color.clear)
									.onChange(of: computeFrame, perform: { _ in
										DispatchQueue.main.async {
											frame = proxy.frame(in: .global)
										}
									})
							}
						)
						.onTapGesture {}
						.onLongPressGesture(perform: {
							handleGestureForMessage(showsMessageActions: true)
						})
						.offset(x: self.offsetX)
						.simultaneousGesture(
							DragGesture(
								minimumDistance: 10,
								coordinateSpace: .local
							)
							.updating($offset) { value, gestureState, _ in
								if message.isDeleted || !channel.config.repliesEnabled {
									return
								}
								// Using updating since onEnded is not called if the gesture is canceled.
								let diff = CGSize(
									width: value.location.x - value.startLocation.x,
									height: value.location.y - value.startLocation.y
								)

								if diff == .zero {
									gestureState = .zero
								} else {
									gestureState = value.translation
								}
							}
						)
						.onChange(of: offset, perform: { _ in
							if offset == .zero {
								// gesture ended or cancelled
								setOffsetX(value: 0)
							} else {
								dragChanged(to: offset.width)
							}
						})

					if message.replyCount > 0 && !message.threadParticipants.isEmpty && !isInThread {
						MessageRepliesView2(
							factory: factory,
							channel: channel,
							message: message,
							replyCount: message.replyCount
						)
					}

					if showsAllInfo && !message.isDeleted {
						if message.isSentByCurrentUser && channel.config.readEventsEnabled {
							HStack(spacing: 4) {
								factory.makeMessageReadIndicatorView(
									channel: channel,
									message: message
								)

//																if messageListConfig.messageDisplayOptions.showMessageDate {
//																		MessageDateView2(message: message)
//																}
							}
						} else if !message.isSentByCurrentUser && !channel.isDirectMessageChannel {
							MessageAuthorAndDateView2(message: message)
						}
//											else if messageListConfig.messageDisplayOptions.showMessageDate {
//														MessageDateView2(message: message)
//												}
					}
				}

				if !message.isSentByCurrentUser {
					MessageSpacer2(spacerWidth: spacerWidth)
				}
			}
		}
		.padding(.top, reactionsShown && !isMessagePinned ? 3 * paddingValue : 0)
		.padding(.horizontal, 10) // messageListConfig.messagePaddings.horizontal)
		.padding(.bottom, showsAllInfo || isMessagePinned ? paddingValue : 2)
		.padding(.top, isLast ? paddingValue : 0)
		.background(isMessagePinned || shouldAnimateBackground ? Color(colors.pinnedBackground) : nil)
		.padding(.bottom, isMessagePinned ? paddingValue / 2 : 0)
	}

	private var shouldAnimateBackground: Bool {
		return true
	}

	private var isMessagePinned: Bool {
		message.pinDetails != nil
	}

	private var contentWidth: CGFloat {
		let padding: CGFloat = 8
		let minimumWidth: CGFloat = 240
		let available = max(minimumWidth, (width ?? 0) - spacerWidth) - 2 * padding
		let avatarSize: CGFloat = CGSize.messageAvatarSize.width + padding
		let totalWidth = message.isSentByCurrentUser ? available : available - avatarSize
		return totalWidth
	}

	private var spacerWidth: CGFloat {
		(width ?? 0) / 4
	}

	private var reactionsShown: Bool {
		!message.reactionScores.isEmpty
			&& !message.isDeleted
			&& channel.config.reactionsEnabled
	}

	private var messageListConfig: MessageListConfig {
		utils.messageListConfig
	}

	private func dragChanged(to value: CGFloat) {
		let horizontalTranslation = value

		if horizontalTranslation < 0 {
			// prevent swiping to right.
			return
		}

		if horizontalTranslation > 0 {
			offsetX = horizontalTranslation
		} else {
			offsetX = 0
		}

		if offsetX > replyThreshold && quotedMessage != message {
//						triggerHapticFeedback(style: .medium)
			withAnimation {
				quotedMessage = message
			}
		}
	}

	private func setOffsetX(value: CGFloat) {
		withAnimation {
			self.offsetX = value
		}
	}

	private func handleGestureForMessage(showsMessageActions: Bool) {
		computeFrame = true
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
			computeFrame = false
//						triggerHapticFeedback(style: .medium)
//						onLongPress(
//								MessageDisplayInfo2(
//										message: message,
//										frame: frame,
//										contentWidth: contentWidth,
//										isFirst: showsAllInfo,
//										showsMessageActions: showsMessageActions
//								)
//						)
		}
	}
}

//
public struct MessageDisplayInfo2 {
	let message: ChatMessage
	let frame: CGRect
	let contentWidth: CGFloat
	let isFirst: Bool
	var showsMessageActions: Bool = true
}

//
//
//
// Added
/// Message spacer view, used for adding space depending on who sent the message..
struct MessageSpacer2: View {
	var spacerWidth: CGFloat?

	var body: some View {
		Spacer()
			.frame(minWidth: spacerWidth)
			.layoutPriority(-1)
	}
}

/// View that's displayed when a message is pinned.
struct MessagePinDetailsView2: View {
	@Injected(\.colors) private var colors
	@Injected(\.images) private var images
	@Injected(\.fonts) private var fonts

	var message: ChatMessage
	var reactionsShown: Bool

	var body: some View {
		HStack {
			Image(uiImage: images.pin)
//								.customizable()
				.frame(maxHeight: 12)
//						Text("\(L10n.Message.Cell.pinnedBy) \(message.pinDetails?.pinnedBy.name ?? L10n.Message.Cell.unknownPin)")
//								.font(fonts.footnote)
		}
		.foregroundColor(Color(colors.textLowEmphasis))
		.frame(height: 16)
		.padding(.bottom, reactionsShown ? 16 : 0)
		.padding(.top, 4)
	}
}

/// View that displays the sending date of a message.
struct MessageDateView2: View {
	@Injected(\.utils) private var utils
	@Injected(\.fonts) private var fonts
	@Injected(\.colors) private var colors

	private var dateFormatter: DateFormatter {
		utils.dateFormatter
	}

	var message: ChatMessage

	var body: some View {
		Text(dateFormatter.string(from: message.createdAt))
			.font(fonts.footnote)
			.foregroundColor(Color(colors.textLowEmphasis))
	}
}

struct MessageAuthorAndDateView2: View {
	@Injected(\.utils) private var utils
	@Injected(\.fonts) private var fonts
	@Injected(\.colors) private var colors

	var message: ChatMessage

	var body: some View {
		HStack {
			Text(message.author.name ?? "")
				.font(fonts.footnoteBold)
				.foregroundColor(Color(colors.textLowEmphasis))
//						if utils.messageListConfig.messageDisplayOptions.showMessageDate {
//								MessageDateView2(message: message)
//						}
			Spacer()
		}
	}
}

/// View shown below a message, when there are replies to it.
struct MessageRepliesView2<Factory: ViewFactory>: View {
	@Injected(\.fonts) private var fonts
	@Injected(\.colors) private var colors

	var factory: Factory
	var channel: ChatChannel
	var message: ChatMessage
	var replyCount: Int

	var threadDestination: Factory.MessageThreadDestination {
		let threadDestination = factory.makeMessageThreadDestination()
		return threadDestination(channel, message)
	}

	var body: some View {
		NavigationLink {
			LazyView(threadDestination)
		} label: {
			HStack {
				if !message.isSentByCurrentUser {
					MessageAvatarView(
						avatarURL: message.threadParticipants[0].imageURL,
						size: .init(width: 16, height: 16)
					)
				}
				Text("\(replyCount) \(repliesText)")
					.font(fonts.footnoteBold)
				if message.isSentByCurrentUser {
					MessageAvatarView(
						avatarURL: message.threadParticipants[0].imageURL,
						size: .init(width: 16, height: 16)
					)
				}
			}
			.padding(.horizontal, 16)
			.overlay(
				Path { path in
					let corner: CGFloat = 16
					let height: CGFloat = 2 * corner
					let startX: CGFloat = 0
					let endX = startX + corner

					path.move(to: CGPoint(x: startX, y: 0))
					path.addLine(to: CGPoint(x: startX, y: height - corner))
					path.addQuadCurve(
						to: CGPoint(x: endX, y: height),
						control: CGPoint(x: startX, y: height)
					)
				}
				.stroke(
					Color(colors.innerBorder),
					style: StrokeStyle(
						lineWidth: 1.0,
						lineCap: .round,
						lineJoin: .round
					)
				)
				.offset(y: -24)
				.rotation3DEffect(
					.degrees(message.isSentByCurrentUser ? 180 : 0),
					axis: (x: 0, y: 1, z: 0)
				)
			)
			.foregroundColor(colors.tintColor)
		}
	}

	var repliesText: String {
		if message.replyCount == 1 {
			return "Reply" // L10n.Message.Threads.reply
		} else {
			return "Replies" // L10n.Message.Threads.replies
		}
	}
}

struct MessageView2<Factory: ViewFactory>: View {
	@Injected(\.utils) private var utils

	private var messageTypeResolver: MessageTypeResolving {
		utils.messageTypeResolver
	}

	var factory: Factory
	var message: ChatMessage
	var contentWidth: CGFloat
	var isFirst: Bool
	@Binding var scrolledId: String?

	var body: some View {
		VStack {
			if messageTypeResolver.hasCustomAttachment(message: message) {
				factory.makeCustomAttachmentViewType(
					for: message,
					isFirst: isFirst,
					availableWidth: contentWidth,
					scrolledId: $scrolledId
				)
			}
//            else if messageTypeResolver.isDeleted(message: message) {
//				factory.makeDeletedMessageView(
//					for: message,
//					isFirst: isFirst,
//					availableWidth: contentWidth
//				)
//			}
            else if !message.attachmentCounts.isEmpty {
				if messageTypeResolver.hasLinkAttachment(message: message) {
					factory.makeLinkAttachmentView(
						for: message,
						isFirst: isFirst,
						availableWidth: contentWidth,
						scrolledId: $scrolledId
					)
				}

				if messageTypeResolver.hasFileAttachment(message: message) {
					factory.makeFileAttachmentView(
						for: message,
						isFirst: isFirst,
						availableWidth: contentWidth,
						scrolledId: $scrolledId
					)
				}

				if messageTypeResolver.hasImageAttachment(message: message) {
					factory.makeImageAttachmentView(
						for: message,
						isFirst: isFirst,
						availableWidth: contentWidth,
						scrolledId: $scrolledId
					)
				}

				if messageTypeResolver.hasGiphyAttachment(message: message) {
					factory.makeGiphyAttachmentView(
						for: message,
						isFirst: isFirst,
						availableWidth: contentWidth,
						scrolledId: $scrolledId
					)
				}

				if messageTypeResolver.hasVideoAttachment(message: message) {
					factory.makeVideoAttachmentView(
						for: message,
						isFirst: isFirst,
						availableWidth: contentWidth,
						scrolledId: $scrolledId
					)
				}
			} else {
				if message.shouldRenderAsJumbomoji {
					EmptyView()
					// EmojiTextView(message: message)
				} else if !message.text.isEmpty {
					factory.makeMessageTextView(
						for: message,
						isFirst: isFirst,
						availableWidth: contentWidth,
						scrolledId: $scrolledId
					)
				}
			}
		}
	}
}
