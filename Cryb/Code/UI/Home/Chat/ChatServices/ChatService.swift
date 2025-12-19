//
//  ChatService.swift
//  Cryb
//
//  Created by Sacha on 25/02/2022.
//

import Foundation
import StreamChat
import StreamChatUI
import StreamChatSwiftUI
import UIKit
class CustomChatMessageReactionAuthorsVC: ChatMessageReactionAuthorsVC {

    override var reactionAuthorCellSize: CGSize {
        CGSize(width: 64, height: 70)
    }

    override func setUpAppearance() {
        super.setUpAppearance()

        topLabel.textColor = UIColor.white
        view.backgroundColor = .black
    }
}

class CustomChatMessageReactionAuthorViewCell: ChatMessageReactionAuthorViewCell {

    override func setUpLayout() {
        super.setUpLayout()

        containerStack.removeArrangedSubview(authorNameLabel)
    }
}

final class ChatService {
    static let shared = ChatService()
    var chatClient: ChatClient!
    var streamChat: StreamChat?

    func start() {
        var chatKey = "pptuq2w5md88"
#if DEBUG
        chatKey = "pptuq2w5md88"
#elseif DEMO
        chatKey = "actrsjnpfwnr"
#elseif RELEASE
        chatKey = "wxt38qkaggcz"
#endif

        
//
//        var chatKey = "nwtqrsve7677"
//    #if DEBUG
//            chatKey = "nwtqrsve7677"
//    #elseif DEMO
//            chatKey = "actrsjnpfwnr"
//    #elseif RELEASE
//            chatKey = "wxt38qkaggcz"
//    #endif
//
//
        
        
        // Register custom UI elements
        var appearance = Appearance()
        appearance.images.openAttachments = UIImage(systemName: "plus")!
        Components.default.reactionAuthorCell = CustomChatMessageReactionAuthorViewCell.self
        Components.default.reactionAuthorsVC = CustomChatMessageReactionAuthorsVC.self

        
        Components.default.messageLayoutOptionsResolver = NoBubblesMessageLayoutOptionsResolver()
        Components.default.messageContentView = CustomMessageContentView.self
        Components.default.messageActionsVC = CrybChatMessageActionsVC.self
        Components.default.galleryView = CrybChatMessageGalleryView.self
        Components.default.galleryAttachmentInjector = CrybGalleryAttachmentViewInjector.self
        Components.default.suggestionsMentionView = CustomMentionSuggestionView.self
       
       // Components.default.giphyView = CrybChatMessageGiphyView.self
     //   Components.default.giphyAttachmentInjector = GiphyGifAttachmentViewInjector.self
        

        Appearance.default = appearance
    
       // Components.default = components
     //   Components.default.channelAvatarView = InitialsChannelAvatarView.self
     //   Components.default.messageComposerVC = CrybChatComposerVC.self
        
        var config = ChatClientConfig(apiKey: .init(chatKey))
        config.isLocalStorageEnabled = false
        chatClient = ChatClient(config: config)
        streamChat = StreamChat(chatClient: chatClient)
        UITextView.appearance().backgroundColor = .clear
    }

    func disconectUser() {
        chatClient.disconnect()
    }
    
    func connect(user: User) {
        var avatarURL: URL?
        if let avatarURLString = user.avatar?.image?.small {
            avatarURL = URL(string: avatarURLString)
        }

        guard let tokenString = user.chatServiceToken, let token = try? Token(rawValue: tokenString) else {
            return
        }
        print("Chat Service Token :- \(tokenString)\n")
        print("Chat user.id :- \(user.id)\n")
        chatClient.connectUser(
            userInfo: .init(
                id: user.id,
                name: user.username?.count ?? 0 > 0 ? user.username : "\(user.firstName ?? "")\(user.lastName ?? "")",
                imageURL: avatarURL
            ),
            token: token
        ) { error in
            if let error = error {
                // Some very basic error handling only logging the error.
                log.error("connecting the user failed \(error)")
                return
            }
            UNUserNotificationCenter
                    .current()
                    .getNotificationSettings(completionHandler: { permission in
                        switch permission.authorizationStatus {
                            case .authorized,.provisional,.ephemeral:
                                print("Chat Service Token :- \(tokenString)\n")
                                print("Chat user.id :- \(user.id)\n")
                                break
                            case .denied,.notDetermined:
                                UNUserNotificationCenter
                                    .current()
                                    .requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                                        if granted {
                                            DispatchQueue.main.async {
                                                UIApplication.shared.registerForRemoteNotifications()
                                            }
                                        }
                                    }
                                break
                            default:
                                print("Unknow Status")
                        }
                    })
                
        }
    }
    
    func regsiterDevice(for deviceToken: Data) {
        print("Push notifcaiton device token \(deviceToken.hexString)\n")
        chatClient.currentUserController().addDevice(.apn(token: deviceToken)) { error in
            if let error = error {
                log.warning("adding a device failed with an error \(error)")
            }
        }
    }
    
    func unRegsisterDevice() {
        guard let device = chatClient.currentUserController().currentUser?.currentDevice else {
            // No device to remove
            return
        }
        chatClient.currentUserController().removeDevice(id: device.id) { error in
            if let error = error {
                print("Error removing the device", error)
            }
        }
    }
}






