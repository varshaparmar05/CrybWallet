//
//  GiphyGifAttamentPreviewView.swift
//  Cryb
//
//  Created by Parth Mangi on 27/06/22.
//

import StreamChat
import StreamChatUI
import UIKit
import GiphyUISDK

class GiphyGifAttachmentPreviewView: _View, AppearanceProvider {
    var giphy: GiphyGifAttachmentPayload? {
        didSet { updateContentIfNeeded() }
    }
    
    let giphyNameLabel = UILabel()
    let giphyMediaView = GPHMediaView()
    let giphyStackView = UIStackView()

    override func setUpAppearance() {
        super.setUpAppearance()
        backgroundColor = UIColor.systemGray6
        layer.cornerRadius = 15
        layer.masksToBounds = true
        layer.borderWidth = 1
        layer.borderColor = appearance.colorPalette.border.cgColor
        
        giphyNameLabel.textColor = appearance.colorPalette.subtitleText
        giphyNameLabel.font = appearance.fonts.subheadlineBold
        
        giphyMediaView.frame = CGRect.init(x: 0.0, y: 0.0, width: 80.0, height: 80.0)
        giphyMediaView.layer.cornerRadius = 15
        giphyMediaView.layer.masksToBounds = true
        giphyMediaView.layer.borderWidth = 1
        
        giphyStackView.spacing = 10.0
        giphyStackView.axis = .horizontal
    }

    override func setUpLayout() {
        super.setUpLayout()

        addSubview(giphyStackView)
        giphyStackView.addArrangedSubview(giphyMediaView)
        giphyStackView.addArrangedSubview(giphyNameLabel)
        giphyStackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 56),
            giphyStackView.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            giphyStackView.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
            giphyStackView.topAnchor.constraint(equalTo: layoutMarginsGuide.topAnchor),
            giphyStackView.bottomAnchor.constraint(equalTo: layoutMarginsGuide.bottomAnchor)
        ])
    }

    override func updateContent() {
        super.updateContent()
        guard let giphyMedia = giphy?.giphyMedia  else { return }
        giphyNameLabel.text = giphyMedia.title
        giphyMediaView.media = giphyMedia
        let aspectRatio = giphyMedia.aspectRatio
        giphyMediaView.frame = CGRect(origin: CGPoint.center, size: CGSize(width: aspectRatio * 0.4, height: aspectRatio * 0.4))
        giphyMediaView.setMedia(giphyMedia, rendition: GPHRenditionType.downsizedSmall, shouldQueueOriginalRendition: true)
    }
}


extension GiphyGifAttachmentPayload: AttachmentPreviewProvider {
    static let preferredAxis: NSLayoutConstraint.Axis = .vertical

    func previewView(components: Components) -> UIView {
        let preview = GiphyGifAttachmentPreviewView()
        if let aspectRatio = preview.giphy?.giphyMedia.aspectRatio {
            preview.frame = CGRect.init(x: 0.0, y: 0.0, width: aspectRatio, height: aspectRatio)
        }
        preview.giphy = self
        return preview
    }
}
