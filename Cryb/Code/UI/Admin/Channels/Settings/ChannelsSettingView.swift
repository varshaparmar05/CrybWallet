//
//  ChannelsSettingsView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 18/02/2022.
//

import SwiftUI

struct ChannelsSettingView: View {
	let channels: [Channel]
	let isLoading: Bool
	let didTapEditChannel: (Channel) -> Void
	let didTapAddChannel: () -> Void
	private var defaultChannels: [Channel] { channels.filter { $0.isDefault } }
	private var addedChannels: [Channel] { channels.filter { !$0.isDefault } }
	@Environment(\.presentationMode) private var presentationMode

	var body: some View {
		VStack {
			ScrollView {
				VStack(alignment: .leading, spacing: 0) {
					Text("View and manage channels and which roles have access to them.")
						.kerning(-0.2)
						.font(Font(UIFont.appFont(size: 13)))
						.padding(.horizontal, 5)

					if !defaultChannels.isEmpty {
						sectionTitle("Default")
							.padding(.top, 30)
							.padding(.bottom, 12)

						VStack(spacing: 12) {
							ForEach(defaultChannels) { channel in
								ItemButton(
									leadingIcon: Image(channel.image ?? "GeneralChannelIcon"),
									leadingText: channel.name,
									trailingText: channel.roles.map { $0.name }.joined(separator: ", ")
								)
							}
						}
					}

					if isLoading && channels.isEmpty {
						VStack {
							Spacer()
							HStack {
								Spacer()
								ProgressView()
								Spacer()
							}.padding()
							Spacer()
						}
					}

					if !addedChannels.isEmpty {
						sectionTitle("Added")
							.padding(.top, 34)
							.padding(.bottom, 12)

						VStack(spacing: 12) {
							ForEach(addedChannels) { channel in
								ItemButton(
									leadingText: channel.name,
									trailingText: channel.roles.map { $0.name }.joined(separator: ", "),
									trailingIcon: R.image.rightArrow.image,
									onTap: {
										didTapEditChannel(channel)
									}
								)
							}
						}
					}

					Spacer()
				}
			}
			Spacer()
			LargeCapsuleButton("Add Channel", style: .gradient, action: didTapAddChannel)
		}
		.padding(.horizontal, 12)
		.navigationBarBackButtonHidden(true)
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItemGroup(placement: .navigationBarLeading) {
				Button(action: {
					presentationMode.wrappedValue.dismiss()
				}, label: {
					R.image.backArrow.image
				})
				StyledText("Channels", font: UIFont.appFont(size: 16, weight: .bold), color: R.color.lightBlack.color)
			}
		}
	}

	func sectionTitle(_ text: String) -> some View {
		Text(text)
			.kerning(-0.2)
			.font(Font(UIFont.appFont(size: 13)))
			.padding(.leading, 7)
	}
}

struct ChannelsSettinView_Previews: PreviewProvider {
	static var previews: some View {
		NavigationView {
			ChannelsSettingView(
				channels: [
					Channel(
						id: "12",
						name: "General",
						color: Color.red,
						unreadMesssages: 0,
						image: nil,
						isNew: false,
						isDefault: true,
						roles: []
					),
					Channel(
						id: "123",
						name: "Developers Internal",
						color: Color.red,
						unreadMesssages: 0,
						image: nil,
						isNew: false,
						isDefault: false,
						roles: [
							ChannelRole(id: "admin", name: "Admins"),
							ChannelRole(id: "devs", name: "Developers")
						]
					),
					Channel(
						id: "1234",
						name: "Trading tips",
						color: Color.red,
						unreadMesssages: 0,
						image: nil,
						isNew: false,
						isDefault: false,
						roles: [
							ChannelRole(id: "manager", name: "Manager"),
							ChannelRole(id: "devs", name: "Developers")
						]
					)
				],
				isLoading: false,
				didTapEditChannel: { _ in },
				didTapAddChannel: {}
			)
		}
	}
}

// Fixes swipe to go back gesture when hiding the navigation Bar
extension UINavigationController: UIGestureRecognizerDelegate {
	override open func viewDidLoad() {
		super.viewDidLoad()
		interactivePopGestureRecognizer?.delegate = self
	}

	public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
		return viewControllers.count > 1
	}
}
