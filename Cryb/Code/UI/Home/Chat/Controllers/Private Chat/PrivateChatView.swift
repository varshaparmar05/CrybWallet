//
//  PrivateChatView.swift
//  Cryb
//
//  Created by Varsha Parmar on 16/06/22.
//

import SwiftUI
import SwiftUI
import StreamChat
import StreamChatSwiftUI
struct PrivateChatView: View {
    @Binding private var showNavigationBar: Bool
    var userstore: UserStore
    private var factory = CustomFactory.shared
    init(userstore:UserStore,showNavigationBar: Binding<Bool>, onSend: @escaping () -> Void) {
        _showNavigationBar = showNavigationBar
         factory.onSend = onSend
        self.userstore = userstore
    }
    
    var body: some View {
        PrivateChatController(userstore: self.userstore)
            .onAppear {
                showNavigationBar = false
            }
            .onDisappear {
                self.showNavigationBar =  Screen_id == 1 ? true : false
            }
    }
}

struct PrivateChatController: UIViewControllerRepresentable {
    var userstore :UserStore!
    class Coordinator {
        var parentObserver: NSKeyValueObservation?
    }
    func makeUIViewController(context: Context) -> UIViewController {
//        let userid:UserId = userstore.user!.id
        let channelListController = ChatService.shared.chatClient.channelListController(
            query: .init(
                filter: .and([.equal(.type, to: .messaging), .containMembers(userIds: [ChatService.shared.chatClient.currentUserId!])]),
                sort: [.init(key: .lastMessageAt, isAscending: false)]
            ),
            filter: { channel in
                channel.isDirectMessageChannel
            }
        )
        channelListController.synchronize()
        let rootVC = CrybPrivateChatVC.make(with: channelListController)
        //        rootVC.userid = userid
        let update: UIViewController =  UINavigationController(rootViewController: rootVC)
        return rootVC
        //   rootVC.userid = userstore.user!.id
        
    }
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        print("controll is here ")
    }
    
    func makeCoordinator() -> Self.Coordinator { Coordinator() }
    
}
