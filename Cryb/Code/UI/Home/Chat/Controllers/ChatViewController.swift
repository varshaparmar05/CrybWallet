//
//  ChatViewController.swift
//  Cryb
//
//  Created by Arun on 01/06/22.
//

import UIKit
import Nuke
import StreamChat
import StreamChatUI
import SwiftUI
import IQKeyboardManagerSwift
import GiphyUISDK

class ChatViewController: UIViewController,ThemeProvider{
    
    @IBOutlet weak var channelnameLbl: UILabel!
    
    @IBOutlet weak var detailBtn: UIButton!
    
    var userstore :UserStore!
    var channel:ChatChannelController!
    
    // lazy var customMessageListView: CustomMessageListView = CustomMessageListView()
    lazy var messageComposerVC = ComposerVC()
    lazy var giphyComposerVC = GiphyComposerVC()
    var searchController: ChatUserSearchController!
    
    
    
    private var messageComposerBottomConstraint: NSLayoutConstraint?
    //    open lazy var keyboardHandler: KeyboardHandler = ComposerKeyboardHandler(
    //        composerParentVC: self,
    //        composerBottomConstraint: messageComposerBottomConstraint
    //    )
    let alertLayoutGuide = UILayoutGuide()
    
    open lazy var messageListVC: ChatMessageListVC = ChatMessageListVC()
    
    
    public var factory = CustomFactory.shared
    
    override func viewDidLoad() {
        super.viewDidLoad()
        messageComposerVC = giphyComposerVC
        messageComposerVC.channelController = channel
        messageComposerVC.userSearchController = ChatService.shared.chatClient.userSearchController()
        
        
        // Add the message composer as a child view controller
        messageComposerVC.view.translatesAutoresizingMaskIntoConstraints = false
        messageComposerVC.willMove(toParent: self)
        addChild(messageComposerVC)
        view.addSubview(messageComposerVC.view)
        messageComposerVC.didMove(toParent: self)
        view.addLayoutGuide(alertLayoutGuide)
        
        NSLayoutConstraint.activate([
            alertLayoutGuide.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            alertLayoutGuide.bottomAnchor.constraint(equalTo: messageComposerVC.view.topAnchor),
            alertLayoutGuide.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            alertLayoutGuide.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        messageComposerBottomConstraint = messageComposerVC.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        messageComposerBottomConstraint?.isActive = true
        setUIElements()
        
        
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
        self.channelnameLbl.text = "#\(channel?.channel?.name ?? "")"
        IQKeyboardManager.shared.enable = false
        Screen_id = 0
        if let members = channel.channel?.lastActiveMembers
        {
            
            
            for obj in members
            {
                if obj.id.lowercased() == userstore.user?.id.lowercased() && obj.isBannedFromChannel == true
                {
                    let blurredView = UIVisualEffectView(effect: UIBlurEffect(style: .light))
                    blurredView.frame = self.view.bounds
                    self.view.addSubview(blurredView)
                    let alert = UIAlertController(title: "Cryb", message: "unfortunately you are not part of this channel now ", preferredStyle: .alert);
                    alert.addAction(UIAlertAction(title: "ok", style: .destructive, handler: { [self] _ in
                        Screen_id = 1
                        self.navigationController?.popViewController(animated: true)
                    }))
                    self.present(alert, animated: true, completion: nil)
                }
            }
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        IQKeyboardManager.shared.enable = true
    }
    
    func setUIElements()  {
        //self.channelNameLbl.text = "#\(channel?.channel?.name ?? "")"
        
        messageListVC.delegate = self
        messageListVC.dataSource = self
        messageListVC.client = factory.chatClient
        
        // Setup Channel Controller
        channel.delegate = self
        channel.synchronize()
        
        
        // Layout
        messageListVC.view.translatesAutoresizingMaskIntoConstraints = false
        addChildViewController(messageListVC, targetView: view)
        NSLayoutConstraint.activate([
            messageComposerVC.view.topAnchor.constraint(equalTo: messageListVC.view.bottomAnchor),
            messageComposerVC.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            messageComposerVC.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        NSLayoutConstraint.activate([
            messageListVC.view.topAnchor.constraint(equalTo: view.topAnchor,constant: 70),
            messageListVC.view.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            messageListVC.view.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            messageListVC.view.bottomAnchor.constraint(equalTo: messageComposerVC.view.topAnchor)
        ])
    }
    
    @IBAction func btnBack(_ sender: Any) {
        Screen_id = 1
        self.navigationController?.popViewController(animated: true)
        //  self.dismiss(animated: true, completion: nil)
    }
    
    
    @IBAction func btnDetail(_ sender: Any) {
        
        let vc = CrybChatDetailVC.instantiate(fromAppStoryboard: .Chat) as CrybChatDetailVC
        vc.channel = channel
        vc.userstore = userstore
        vc.delegate = self
        self.presentPanModal(vc)
    }
    
    @IBAction func btnSearch(_ sender: Any) {
        let chatMessageSearchVC = ChatMessageSearchVC.instantiate(fromAppStoryboard: .Chat) as ChatMessageSearchVC
        chatMessageSearchVC.searchController = ChatService.shared.chatClient.messageSearchController()
        chatMessageSearchVC.channel = channel
        chatMessageSearchVC.modalPresentationStyle = .overCurrentContext
        present(chatMessageSearchVC, animated: true, completion: nil)
    }
}

extension ChatViewController: ChatMessageListVCDataSource {
    var messages: [ChatMessage] {
        return self.messages
    }
    
    open func channel(for vc: ChatMessageListVC) -> ChatChannel? {
        channel.channel
    }
    
    open func numberOfMessages(in vc: ChatMessageListVC) -> Int {
        channel.messages.count
    }
    
    open func chatMessageListVC(_ vc: ChatMessageListVC, messageAt indexPath: IndexPath) -> ChatMessage? {
        return channel.messages[indexPath.item]
    }
    
    open func chatMessageListVC(
        _ vc: ChatMessageListVC,
        messageLayoutOptionsAt indexPath: IndexPath
    ) -> ChatMessageLayoutOptions {
        guard let channel = self.channel.channel else { return [] }
        return components.messageLayoutOptionsResolver.optionsForMessage(
            at: indexPath,
            in: channel,
            with: AnyRandomAccessCollection(self.channel.messages),
            appearance: appearance
        )
    }
}

extension ChatViewController: ChatMessageListVCDelegate {
    func chatMessageListVC(_ vc: ChatMessageListVC, didTapOnMessageListView messageListView: ChatMessageListView, with gestureRecognizer: UITapGestureRecognizer) {
        print("Tapp")
    }
    
    open func chatMessageListVC(
        _ vc: ChatMessageListVC,
        willDisplayMessageAt indexPath: IndexPath
    ) {
        
        // Load previous messages before showing the last 10 messages.
        if indexPath.row < channel.messages.count - 10 {
            return
        }
        
        channel.loadPreviousMessages()
    }
    
    open func chatMessageListVC(
        _ vc: ChatMessageListVC,
        didTapOnAction actionItem: ChatMessageActionItem,
        for message: ChatMessage
    ) {
        // Handle message actions
        switch actionItem {
        case is EditActionItem:
            dismiss(animated: true) { [weak self] in
                self?.messageComposerVC.content.editMessage(message)
            }
        case is InlineReplyActionItem:
            dismiss(animated: true) { [weak self] in
                self?.messageComposerVC.content.quoteMessage(message)
            }
        case is ThreadReplyActionItem:
            dismiss(animated: true) { [weak self] in
                self?.navigationController?.isNavigationBarHidden = false
                self?.messageListVC.showThread(messageId: message.id)
            }
        default:
            return
        }
    }
    
    open func chatMessageListVC(_ vc: ChatMessageListVC, scrollViewDidScroll scrollView: UIScrollView) {
        // Handle scroll events, and check if the last message was read, to mark the channel read.
        if messageListVC.listView.isLastCellFullyVisible, self.channel.channel?.isUnread == true {
            channel.markRead()
        }
    }
    
}
extension ChatViewController : CrybChatDetailVCVCProtocol{
    func dismissViewAfterMemberlistSelection(channel: ChatChannelController) {
        let vc = CrybChatMemberListVC.instantiate(fromAppStoryboard: .Chat) as CrybChatMemberListVC
        vc.channel = channel
        vc.userstore = userstore
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func dismissViewForPinnedMessageSelection(channel: ChatChannelController) {
        let vc = CrybchatPinnedMessageVC.instantiate(fromAppStoryboard: .Chat)
        vc.channel = channel
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
extension ChatViewController: ChatChannelControllerDelegate {
    
    open func channelController(
        _ channelController: ChatChannelController,
        didUpdateMessages changes: [ListChange<ChatMessage>]
    ) {
        messageListVC.updateMessages(with: changes)
    }
    
    open func channelController(
        _ channelController: ChatChannelController,
        didUpdateChannel channel: EntityChange<ChatChannel>
    ) {
        let channelUnreadCount = channelController.channel?.unreadCount ?? .noUnread
        
        // messageListVC.scrollToLatestMessageButton.content = channelController
        // messageListVC.scrollToLatestMessageButton.content = channelUnreadCount
    }
    
    open func channelController(
        _ channelController: ChatChannelController,
        didChangeTypingUsers typingUsers: Set<ChatUser>
    ) {
        guard channelController.areTypingEventsEnabled else { return }
        
        let currentUserId = channelController.client.currentUserId
        
        let typingUsersWithoutCurrentUser = typingUsers
            .sorted { $0.id < $1.id }
            .filter { $0.id != currentUserId }
        
        if typingUsersWithoutCurrentUser.isEmpty {
            messageListVC.hideTypingIndicator()
        } else {
            messageListVC.showTypingIndicator(typingUsers: typingUsersWithoutCurrentUser)
        }
    }
}
extension UIViewController {
    func addChildViewController(_ child: UIViewController, targetView superview: UIView) {
        child.willMove(toParent: self)
        addChild(child)
        superview.addSubview(child.view)
        child.didMove(toParent: self)
    }
}
class CustomMessageContentView: ChatMessageContentView {
    var flagicon: UIImageView?
    override open func updateContent() {
        super.updateContent()
        textView?.textColor = UIColor(red: 22.0/255.0, green: 28.0/255.0, blue: 38.0/255.0, alpha: 1.0)
        if content?.isShadowed == true {
            textView?.textColor = appearance.colorPalette.textLowEmphasis
        }
        if content?.isDeleted == true {
            textView?.backgroundColor =  appearance.colorPalette.background2
            //    textView?.textColor = .lightGray
            textView?.text = "This message is no longer available"
        }
        if content?.isFlaggedByCurrentUser == true {
            textView?.backgroundColor =  .yellow
            
        }
        
        if content?.isPinned == true {
            // onlyVisibleToYouLabel?.isHidden = false
            //  onlyVisibleToYouLabel?.text = "this pinned"
            self.backgroundColor = UIColor(red: 247.0/255.0, green: 246.0/255.0, blue: 228/255.0, alpha: 1.0)
        }
        let width = Int(textView?.frame.width ?? 0)+40
        
        let height = Int(textView?.frame.height ?? 000)+10
        
        
        textView?.font = UIFont(name: "Karla-Regular", size: 14)
        textView?.textContainerInset = UIEdgeInsets.zero
        textView?.textContainer.lineFragmentPadding = 0
        
        authorNameLabel?.textColor = UIColor(red: 247.0/255.0, green: 147.0/255.0, blue: 26.0/255.0, alpha: 1.0)
        authorNameLabel?.font = UIFont(name: "Karla-Bold", size: 15)
        
        flagicon = UIImageView.init(frame: CGRect.init(x: width, y: height, width: 15, height: 15))
        flagicon?.image = UIImage.init(systemName: "star")
        flagicon?.tintColor = .systemYellow
        
        timestampLabel?.textColor = UIColor(red: 22.0/255.0, green: 28.0/255.0, blue: 38.0/255.0, alpha: 0.4)
        timestampLabel?.font = UIFont(name: "Karla-Regular", size: 12)
        
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        label.setDefaultImage(name: content?.author.name ?? "Cryb")
        label.textAlignment = .center
        label.font = UIFont.init(name: "Karla-Bold", size: 26)
        let image = UIImage.imageWithLabel(label: label)
        
        if content?.author.imageURL == nil {
            authorAvatarView?.imageView.image = image
        }
    }
}
final class CrybChatMessageActionsVC: ChatMessageActionsVC {
    
    override var messageActions: [ChatMessageActionItem] {
        var actions = super.messageActions
        actions.append(pinMessageActionItem())
        return actions
    }
    
    func pinMessageActionItem() -> ChatMessageActionItem {
        PinMessageActionItem(strTitle: message?.isPinned ?? false ? "Unpin Message" : "Pin Message", action: { [weak self] _ in
            guard let self = self else { return }
            
            if let pinMessage = self.messageController.message?.isPinned {
                if pinMessage == false {
                    self.messageController.pin(.expirationTime(120))
                } else {
                    self.messageController.unpin()
                }
            }
            self.delegate?.chatMessageActionsVCDidFinish(self)
        },
                             appearance: appearance
        )
    }
    
    struct PinMessageActionItem: ChatMessageActionItem {
        
        var title: String = ""
        var isDestructive: Bool { false }
        let icon: UIImage
        let action: (ChatMessageActionItem) -> Void
        
        init(strTitle : String,
             action: @escaping (ChatMessageActionItem) -> Void,
             appearance: Appearance = .default
        ) {
            self.action = action
            self.title = strTitle
            icon = UIImage(systemName: "pin.fill")!
        }
    }
}

final class CrybGalleryAttachmentViewInjector: GalleryAttachmentViewInjector {
    override var galleryViewAspectRatio: CGFloat? { nil }
}

final class CrybChatMessageGalleryView: ChatMessageGalleryView {
    private lazy var stackView = ContainerStackView()
    
    override func setUpAppearance() {
        super.setUpAppearance()
        
        (itemSpots + [moreItemsOverlay]).forEach {
            $0.layer.cornerRadius = 10
            $0.layer.masksToBounds = true
        }
    }
    
    override func setUpLayout() {
        stackView.spacing = 15
        stackView.distribution = .equal
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        
        itemSpots.forEach {
            stackView.addArrangedSubview($0)
            $0.heightAnchor.constraint(equalTo: $0.widthAnchor).isActive = true
        }
        
        let lastSpot = itemSpots.last!
        addSubview(moreItemsOverlay)
        NSLayoutConstraint.activate([
            moreItemsOverlay.leadingAnchor.constraint(equalTo: lastSpot.leadingAnchor),
            moreItemsOverlay.trailingAnchor.constraint(equalTo: lastSpot.trailingAnchor),
            moreItemsOverlay.topAnchor.constraint(equalTo: lastSpot.topAnchor),
            moreItemsOverlay.bottomAnchor.constraint(equalTo: lastSpot.bottomAnchor)
        ])
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
class CustomMentionSuggestionView: ChatMentionSuggestionView {
    override func setUpLayout() {
        super.setUpLayout()
        
        textContainer.removeArrangedSubview(usernameTagLabel)
        mentionSymbolImageView.removeFromSuperview()
    }
}

