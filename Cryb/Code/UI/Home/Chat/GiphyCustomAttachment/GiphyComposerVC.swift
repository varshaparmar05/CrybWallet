//
//  GiphyComposerVC.swift
//  Cryb
//
//  Created by Parth Mangi on 22/06/22.
//

import Foundation
import UIKit
import Nuke
import StreamChat
import StreamChatUI
import GiphyUISDK

protocol PickingGiphyMedia {
    func picked(giphyViewController: GiphyViewController, media: GPHMedia, contentType: GPHContentType)
}

class GiphyComposerVC: ComposerVC,GiphyDelegate {
    
    lazy var giphyPicker : GiphyViewController = {
        let giphyPicker = GiphyViewController()
        //Set the theme type (GPHThemeType) to be .dark, .light, .lightBlur, .darkBlur or .automatic.  The automatic option follows the current Dark Mode setting of the device.
        giphyPicker.theme = GPHTheme(type: .light)
        giphyPicker.mediaTypeConfig = [.recents,.gifs]
        GiphyViewController.trayHeightMultiplier = 0.7
        giphyPicker.showConfirmationScreen = false
        giphyPicker.shouldLocalizeSearch = true
        giphyPicker.delegate = self
        giphyPicker.dimBackground = true
        giphyPicker.enableDynamicText = true
        giphyPicker.modalPresentationStyle = .overCurrentContext
        return giphyPicker
    }()
   
    public override var attachmentsPickerActions: [UIAlertAction] {
        let showGiphyPickerAction = UIAlertAction(
            title: "Giphy",
            style: .default,
            handler: { [weak self] _ in
                self?.showGiphyPicker()
            }
        )
        // Here we return the super actions to get
        // the default actions and add our new one
        return super.attachmentsPickerActions + [showGiphyPickerAction]
    }
    
    func showGiphyPicker() {
        self.present(giphyPicker, animated: true)
    }
    
    
    //MARK: Giphy Delegate methods

    func didSelectMedia(giphyViewController: GiphyUISDK.GiphyViewController, media: GiphyUISDK.GPHMedia, contentType: GiphyUISDK.GPHContentType) {
        // your user tapped a GIF!
        let giphyAttachment = [GiphyGifAttachmentPayload(giphyMedia: media)].map(AnyAttachmentPayload.init)
        content.attachments.append(contentsOf: giphyAttachment)
        GPHCache.shared.clear() //Clear the cache every time controller gets dismissed.
        giphyPicker.dismiss(animated: true, completion: nil)
    }
        
    func didDismiss(controller: GiphyViewController?) {
       // your user dismissed the controller without selecting a GIF.
    }

    func didTapSuggestion(_ suggestion: GiphyUISDK.GPHSuggestion) {}

    func errorDidOccur(_ error: Error) {}
      
    func didSearch(for term: String) {}

    func didCreate(for term: String) {}
}

//Need to use below theme params when need to customise Gipy Theme as per Chat Composer Theme
public class ExampleTheme: GPHTheme {
    public override init() {
        super.init()
        self.type = .light
    }
    
    public override var textFieldFont: UIFont? {
        return UIFont.italicSystemFont(ofSize: 15.0)
    }
      
    public override var textColor: UIColor {
        return .black
    }

    public override var stickerBackgroundColor: UIColor { return .clear }

    public override var tabBarSwitchSelectedColor: UIColor { return .yellow }

}
