//
//  GiphyAttachmentViewInjector.swift
//  Cryb
//
//  Created by Parth Mangi on 22/06/22.
//

import StreamChat
import StreamChatUI
import UIKit
import GiphyUISDK


class GiphyGifAttachmentViewInjector: AttachmentViewInjector {
        
    var giphy: GiphyGifAttachmentPayload? {
        didSet { updateContent() }
    }
    
    
    open lazy var giphyImageView: ChatMessageInteractiveAttachmentView = {
        let giphyView = contentView
            .components
            .giphyAttachmentView.init()
        
        giphyView.contentMode = .scaleAspectFit
        giphyView.isUserInteractionEnabled = true
        giphyView.clipsToBounds = true
        return giphyView
    }()
    
    override func contentViewDidLayout(options: ChatMessageLayoutOptions) {
        super.contentViewDidLayout(options: options)
        contentView.bubbleView?.clipsToBounds = true
        contentView.bubbleContentContainer.insertArrangedSubview(giphyImageView, at: 0, respectsLayoutMargins: false)
    }
    
    override func contentViewDidUpdateContent() {
        super.contentViewDidUpdateContent()
        giphyImageView.content = giphyAttachments.first
        if let giphyGifAttachmentPayload = attachments(payloadType:GiphyGifAttachmentPayload.self).first {
            giphy = giphyGifAttachmentPayload.payload
        }
    }
    
    func updateContent() {
        //
    }
}

private extension GiphyGifAttachmentViewInjector {
    var giphyAttachments: [ChatMessageGiphyAttachment] {
        contentView.content?.giphyAttachments ?? []
    }
}

final class CrybChatMessageGiphyView : ChatMessageGiphyView {
    
    private lazy var stackView = ContainerStackView()
    
    override func setUpAppearance() {
        super.setUpAppearance()
    }
    
    override func setUpLayout() {
        
        stackView.spacing = 15
        stackView.distribution = .equal
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        
//        itemSpots.forEach {
//            stackView.addArrangedSubview($0)
//            $0.heightAnchor.constraint(equalTo: $0.widthAnchor).isActive = true
//        }
//
//        let lastSpot = itemSpots.last!
//        addSubview(moreItemsOverlay)
//        NSLayoutConstraint.activate([
//            moreItemsOverlay.leadingAnchor.constraint(equalTo: lastSpot.leadingAnchor),
//            moreItemsOverlay.trailingAnchor.constraint(equalTo: lastSpot.trailingAnchor),
//            moreItemsOverlay.topAnchor.constraint(equalTo: lastSpot.topAnchor),
//            moreItemsOverlay.bottomAnchor.constraint(equalTo: lastSpot.bottomAnchor)
//        ])
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
