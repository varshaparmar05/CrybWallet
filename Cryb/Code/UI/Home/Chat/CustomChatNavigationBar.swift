//
//  CustomChatNavigationBar.swift
//  Cryb
//
//  Created by Sacha on 25/02/2022.
//

import Foundation
import StreamChat
import StreamChatSwiftUI
import SwiftUI

struct CustomChannelModifier: ChatChannelHeaderViewModifier {
	var channel: ChatChannel

	func body(content: Content) -> some View {
		content.toolbar {
			CustomChatChannelHeader(channel: channel)
		}
	}
}

struct CustomChatChannelHeader: ToolbarContent {
	public var channel: ChatChannel
    

	public var body: some ToolbarContent {
		ToolbarItem(placement: .navigationBarLeading) {
			Text("# \(channel.name ?? "")")
				.foregroundColor(R.color.orange.color)
				.font(R.font.karlaBold(size: 15)?.asFont)
                .navigationBarBackButtonHidden(true)
        }
    }
}
