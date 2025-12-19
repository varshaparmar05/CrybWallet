//
//  ChatView.swift
//  Cryb
//
//  Created by Arun on 30/05/22.
//

import Foundation
import SwiftUI
import StreamChat
import StreamChatSwiftUI

struct ChatView: View{
   
  @Binding private var showNavigationBar: Bool
  private var factory = CustomFactory.shared
  private let channelController: ChatChannelController
    var userstore: UserStore
    init(userstore:UserStore,channelController:ChatChannelController,showNavigationBar: Binding<Bool>, onSend: @escaping () -> Void) {
        _showNavigationBar = showNavigationBar
         factory.onSend = onSend
        self.channelController = channelController
        self.userstore = userstore
    }
    
    var body: some View {
        
        ChatController(Channel: self.channelController, userstore: self.userstore)
            .onAppear {
                showNavigationBar = false
            }
            .onDisappear {
                if Screen_id == 1 {
                    self.showNavigationBar = true
                }
                else{
                    self.showNavigationBar = false
                }
            }
    }
}

struct ChatController: UIViewControllerRepresentable {
    var Channel:ChatChannelController
    var userstore :UserStore!
    func makeUIViewController(context: Context) -> UIViewController {
        let story  = UIStoryboard(name: "Chat", bundle: nil)
        let chatView = story.instantiateViewController(withIdentifier: "ChatViewController") as! ChatViewController
        chatView.channel = Channel
        chatView.userstore = userstore
        return chatView
    }
    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
        print("controller presented")
    }
  
}



//struct ChatMemberController: UIViewControllerRepresentable {
//
//    var Channel:ChatChannelController
//    func makeUIViewController(context: Context) -> UIViewController {
//
//        let story  = UIStoryboard(name: "Chat", bundle: nil)
//
//        let chatView = story.instantiateViewController(withIdentifier: "CrybChatMemberListVC") as! CrybChatMemberListVC
//          chatView.channel = Channel
//          return chatView
//
//    }
//    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
//
//        print("controller presented")
//
//    }
//}
