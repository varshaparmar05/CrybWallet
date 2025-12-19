//
//  GiphyAttachmentPayload.swift
//  Cryb
//
//  Created by Parth Mangi on 22/06/22.
//

import Foundation

import StreamChat
import StreamChatUI
import GiphyUISDK

struct GiphyGifAttachmentPayload: AttachmentPayload {
    static let type: AttachmentType = .giphygif
    let giphyMedia : GPHMedia
}
