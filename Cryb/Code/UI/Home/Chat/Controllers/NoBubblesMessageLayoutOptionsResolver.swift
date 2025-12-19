//
//  NoBubblesMessageLayoutOptionsResolver.swift
//  Cryb
//
//  Created by kaushal panchal on 02/06/22.
//

import UIKit
import StreamChat
import StreamChatUI

class NoBubblesMessageLayoutOptionsResolver: ChatMessageLayoutOptionsResolver {
    override func optionsForMessage(at indexPath: IndexPath, in channel: ChatChannel, with messages: AnyRandomAccessCollection<ChatMessage>, appearance: Appearance) -> ChatMessageLayoutOptions {
        // Get options for the message at given indexPath to change it.
        var options = super.optionsForMessage(at: indexPath, in: channel, with: messages, appearance: appearance)
        options.remove(.bubble)
        return options
    }
}
