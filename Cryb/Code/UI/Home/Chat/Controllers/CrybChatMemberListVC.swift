//
//  CrybChatMemberListVC.swift
//  Cryb
//
//  Created by Varsha Parmar on 07/06/22.
//

import Foundation
import Nuke
import StreamChat
import StreamChatUI
import UIKit
import IQKeyboardManagerSwift

class CrybChatMemberListVC: UIViewController,ChatChannelMemberListControllerDelegate {
    enum State {
        case searching, loading, noUsers, selected, error
    }
    lazy var formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .short
        formatter.doesRelativeDateFormatting = true
        return formatter
    }()
    
    var channel:ChatChannelController!
    @IBOutlet weak var viewForComposer: UIView!
    @IBOutlet var mainStackView: UIStackView!
    var userstore :UserStore!
    @IBOutlet weak var addMemeberView: UIView!
    @IBOutlet weak var addMemeberViewHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var searchBarHeightConstant: NSLayoutConstraint!
    
    var isAddmemberVisible = true {
        willSet {
            addMemeberView.isHidden = !newValue
            addMemeberViewHeightConstant.constant = newValue == true ? 65 : 0
        }
    }
    
    var isSearchbarVisible = true {
        willSet {
            searchBar.isHidden = !newValue
            searchBarHeightConstant.constant = newValue == true ? 46 : 0
        }
    }
    //MARK:- All Action methods--------------------------------------------------
    @IBOutlet weak var searchBar   : UITextField! {
        didSet {
            searchBar.setLeftPaddingPoints(20.0)
            searchBar.setupRightImage(imageName: "magnifying-glass")
            searchBar.attributedPlaceholder = NSAttributedString(
                string: "Search member...", attributes: [NSAttributedString.Key.foregroundColor: UIColor(red: 22.0/255.0, green: 28.0/255.0, blue: 38.0/255.0, alpha: 1.0)]
            )
        }
    }
    class DemoComposerVC: ComposerVC {
        override func createNewMessage(text: String) {
            guard let navController = parent?.parent as? UINavigationController,
                  let controller = channelController else { return }
            
            //            let createMessage: (String) -> Void = {
            //                super.createNewMessage(text: $0)
            //            }
            
            // Create the Channel on backend
            controller.synchronize { [weak self] error in
                if let error = error {
                    self?.presentAlert(title: "Error when creating the channel", message: error.localizedDescription)
                    return
                }
                
                // Send the message
                //                createMessage(text)
                
                // Present the new chat and controller
                let vc = CustomChannelVC()
               
                vc.channelController = controller
                navController.popToRootViewController(animated: false)
                navController.pushViewController(vc, animated: true)
                navController.isNavigationBarHidden = false
                let backButton = UIBarButtonItem()
                backButton.title = ""
                backButton.tintColor = .label
                navController.navigationBar.topItem?.backBarButtonItem = backButton
            }
        }
    }
    var composerView: DemoComposerVC!
    @IBOutlet var MemberListTableview: UITableView!
    var searchController: ChatUserSearchController!
    @IBOutlet weak var lblMembecount: UILabel!
    @IBOutlet weak var lblname: UILabel!
    var memberListController: ChatChannelMemberListController! {
        didSet {
            memberListController.delegate = self
            memberListController.synchronize()
        }
    }
    var users = [ChatUser]()
    var tempMember = [ChatUser]()
    @IBOutlet weak var messageComposerBottomConstraint: NSLayoutConstraint!
    
    //MARK:- Life cycle-----------------------------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
        gradient.frame = self.view.bounds
        searchBar.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        composerView = DemoComposerVC()
        composerView.view.translatesAutoresizingMaskIntoConstraints = false
        addChild(composerView) // , targetView: view)
        viewForComposer.addSubview(composerView.view)
        composerView.view.leadingAnchor.constraint(equalTo: viewForComposer.safeAreaLayoutGuide.leadingAnchor)
            .isActive = true
        composerView.view.trailingAnchor.constraint(equalTo: viewForComposer.safeAreaLayoutGuide.trailingAnchor) .isActive = true
        composerView.view.topAnchor.constraint(equalTo: viewForComposer.safeAreaLayoutGuide.topAnchor) .isActive = true
        composerView.view.bottomAnchor.constraint(equalTo: viewForComposer.safeAreaLayoutGuide.bottomAnchor) .isActive = true
        viewForComposer.isHidden = true
        isAddmemberVisible = true
        isSearchbarVisible = true
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Screen_id = 0
        self.setupUI()
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
      
        self.navigationController?.isNavigationBarHidden =  true
        IQKeyboardManager.shared.enable = false
        resignFirstResponder()
    }
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        IQKeyboardManager.shared.enable = true
    }
    @objc func keyboardWillChangeFrame(notification: NSNotification) {
        guard
            let frame = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue,
            let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
            let curve = notification.userInfo![UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt
        else { return }
        
        let localFrame = view.convert(frame, from: nil)
        // message composer follows keyboard
        messageComposerBottomConstraint?.constant = (view.bounds.height - localFrame.minY)
        
        UIView.animate(
            withDuration: duration,
            delay: 0.0,
            options: UIView.AnimationOptions(rawValue: curve),
            animations: { [weak self] in
                self?.view.layoutIfNeeded()
            }
        )
    }
    
    func setupUI(){
        users = channel.channel!.lastActiveMembers
        tempMember = users
        lblMembecount.text = "\(users.count) Members"
        self.MemberListTableview.reloadData()
    }
    func update(for state: State) {
        switch state {
        case .error:
            // TODO: error handling
            break
        case .searching:
            MemberListTableview.alpha = 1
        case .noUsers,.loading, .selected:
            MemberListTableview.alpha = 0
        }
    }
    
    func selectUserAction(obj:ChatUser) {
        
        let userController = ChatService.shared.chatClient.userController(userId: obj.id)
        //     let memberController = ChatService.shared.chatClient.memberController(userId: obj.id, in: channel.channel!.id)
        var strblock = "Block"
        var strmute = "Mute"
        
        if let block = userController.user?.isBanned, block as Bool == true {
            strblock = "Unblock"
        }else
        {
            strblock = "Block"
        }
        if let muteObject = channel.channel?.isMuted, muteObject == true {
            strmute = "Unmute"
        }else
        {
            strmute = "Mute"
        }
        
        var selectedUserids = Set<String>()
        selectedUserids.insert(obj.id)
        // create an actionSheet
        let actionSheetController: UIAlertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        // create an action
        
        
        
        if obj.userRole == .admin
        //|| obj.userRole == .owner
        {
            
            let firstAction: UIAlertAction = UIAlertAction(title: "Remove", style: .default) { [self] action -> Void in
                
                channel.removeMembers(userIds: selectedUserids) { [unowned self] error in
                    if let error = error {
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                    } else {
                        self.setupUI()
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: "Removed")
                    }
                }
            }
            let secondAction: UIAlertAction = UIAlertAction(title: strmute, style: .default) { [self] action -> Void in
                
                if let muteObject = channel.channel?.isMuted, muteObject == true {
                    userController.unmute { error in
                        if let error = error {
                            self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                        } else {
                            self.setupUI()
                            self.showAlertMessage(vc: self, titleStr: appName, messageStr: "UnMuted")
                        }
                    }
                } else {
                    userController.mute { error in
                        // handle possible errors
                        if let error = error {
                            self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                        } else {
                            self.showAlertMessage(vc: self, titleStr: appName, messageStr: "Muted")
                        }
                        
                        /// 2: Call `ChatUserController.unmute` to unmute the user.
                    }
                }
            }
            
            
            let fourthAction: UIAlertAction = UIAlertAction(title: obj.isBanned ? "Unban" : "Ban", style: .default) { [self] action -> Void in
                
            
                
                
            }
            actionSheetController.addAction(firstAction)
            actionSheetController.addAction(secondAction)
            actionSheetController.addAction(fourthAction)
        }
        
        let ThirdAction: UIAlertAction = UIAlertAction(title: "Message", style: .default) { [self] action -> Void in
            viewForComposer.isHidden = false
            update(for: .selected)
            let client = ChatService.shared.chatClient
            let userID : UserId = userstore.user?.id ?? ""
            let selectedUserIds: Set<UserId> = [obj.id, userID]
            do {
                composerView.channelController = try client!
                    .channelController(
                        createDirectMessageChannelWith: selectedUserIds,
                        name: "",
                        imageURL: nil,
                        extraData: [:]
                    )
                composerView.createNewMessage(text: "")
            } catch {
                print(error.localizedDescription)
            }
            print("Second Action pressed")
        }
        
        let cancelAction: UIAlertAction = UIAlertAction(title: "Cancel", style: .cancel) { action -> Void in
        }
        
        // add actions
        
        actionSheetController.addAction(ThirdAction)
        actionSheetController.addAction(cancelAction)
        
        
        // present an actionSheet...
        // present(actionSheetController, animated: true, completion: nil)   // doesn't work for iPad
        
        //   actionSheetController.popoverPresentationController?.sourceView = yourSourceViewName // works for both iPhone & iPad
        
        present(actionSheetController, animated: true) {
            print("option menu presented")
        }
    }
    
    @IBAction func clickAddMembers(_ sender: Any){
        let storyboard = UIStoryboard(name: "Chat", bundle: .main)
        let createGroupController = storyboard.instantiateViewController(withIdentifier: "CrybAllMemberListVC")
        as! CrybAllMemberListVC
        createGroupController.searchController = ChatService.shared.chatClient.userSearchController()
        createGroupController.channel =  channel
        self.present(createGroupController, animated: true, completion: nil)
        //   navigationController?.pushViewController(createGroupController, animated: true)
    }
    
    @objc func textFieldDidChange(_ textField: UITextField) {
        if self.tempMember.count > 0 {
            self.users = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines).count ?? 0 > 0 ? self.tempMember.filter {
                return $0.name?.range(of: textField.text ?? "", options: .caseInsensitive) != nil
            } : self.tempMember
            self.MemberListTableview.reloadData()
        }
    }
    
    @IBAction func clickBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    func memberListController(
        _ controller: ChatChannelMemberListController,
        didChangeMembers changes: [ListChange<ChatChannelMember>]
    ) {
        MemberListTableview.beginUpdates()
        
        for change in changes {
            switch change {
            case let .insert(_, index: index):
                MemberListTableview.insertRows(at: [index], with: .automatic)
            case let .move(_, fromIndex: fromIndex, toIndex: toIndex):
                MemberListTableview.moveRow(at: fromIndex, to: toIndex)
            case let .update(_, index: index):
                MemberListTableview.reloadRows(at: [index], with: .automatic)
            case let .remove(_, index: index):
                MemberListTableview.deleteRows(at: [index], with: .automatic)
            }
        }
        
        MemberListTableview.endUpdates()
    }
    
}


extension CrybChatMemberListVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        users.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! UserCredentialsCell
        let user = users[indexPath.row]
        
       
        if user.id.lowercased() != userstore.user?.id.lowercased() {
            cell.nameLabel.text = user.name ?? "Cryb \(indexPath.row+1)"
            cell.nameLabel.textColor = .black
        }else
        {
            cell.nameLabel.text = "You"
            cell.nameLabel.textColor = .red
        }
        if let imageURL = user.imageURL {
            Nuke.loadImage(with: imageURL, into: cell.avatarView)
        } else {
            cell.avatarView.isHidden = true
           cell.lblNameimg.setDefaultImage(name: user.name ?? "Cryb")
        }
        cell.avatarView.backgroundColor = view.tintColor
        
        if let lastActive = user.lastActiveAt {
            cell.descriptionLabel.text = "Last seen: " + formatter.string(from: lastActive)
        } else {
            cell.descriptionLabel.text = "Never seen"
        }
        
        cell.user = user
        
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let user = users[indexPath.row]
        if user.id.lowercased() != userstore.user?.id.lowercased() {
            selectUserAction(obj: user)
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        72
    }
}
