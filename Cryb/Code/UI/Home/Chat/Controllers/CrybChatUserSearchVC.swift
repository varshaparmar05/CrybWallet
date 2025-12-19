//
//  CrybChatUserSearchVC.swift
//  Cryb
//
//  Created by Varsha Parmar on 15/06/22.
//

import Foundation
import Nuke
import StreamChat
import StreamChatUI
import UIKit


class AvatarView: UIImageView {
    override func updateConstraints() {
        super.updateConstraints()
        translatesAutoresizingMaskIntoConstraints = false
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        clipsToBounds = true
        layer.cornerRadius = frame.width / 2.0
        contentMode = .scaleAspectFill
    }
}

class UserCredentialsCell: UITableViewCell {
    @IBOutlet var mainStackView: UIStackView! {
        didSet {
            mainStackView.isLayoutMarginsRelativeArrangement = true
        }
    }
    
    @IBOutlet weak var lblNameimg: UILabel!
    @IBOutlet var nameLabel: UILabel!
    @IBOutlet var descriptionLabel: UILabel!
    
    @IBOutlet var avatarView: AvatarView!
    @IBOutlet var accessoryImageView: UIImageView!
    
    var user: ChatUser?
}

class CrybChatUserSearchVC: UIViewController {
    enum State {
        case searching, loading, noUsers, selected, error
    }
    
    // Composer subclass intended to be only used in this VC
  
    @IBOutlet var tableView: UITableView!
    @IBOutlet var noMatchView: UIView!
    @IBOutlet var searchFieldStack: UIStackView!
    @IBOutlet var searchField: UISearchTextField!
    @IBOutlet var activityIndicator: UIActivityIndicatorView!
    @IBOutlet var mainStackView: UIStackView!
    @IBOutlet var alertView: UIView!
    @IBOutlet var alertImage: UIImageView!
    @IBOutlet var alertText: UILabel!
   // let alertLayoutGuide = UILayoutGuide()
    
    @IBOutlet weak var viewForComposer: UIView!
    var composerView: ComposerVC!
    var messageComposerBottomConstraint: NSLayoutConstraint?
    
    var searchController: ChatUserSearchController!
    
    var users: [ChatUser] {
        searchController.userArray
    }
    
    var selectedUserIds: Set<String> {
        Set(searchField.tokens.compactMap { ($0.representedObject as? ChatUser)?.id })
    }
    
    var operation: DispatchWorkItem?
    let throttleTime = 1000
    
    lazy var formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .short
        formatter.doesRelativeDateFormatting = true
        return formatter
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Remove the back button title
        let backButton = UIBarButtonItem()
        backButton.title = ""
        backButton.tintColor = .label
        navigationController?.navigationBar.topItem?.backBarButtonItem = backButton
        
        tableView.delegate = self
        tableView.dataSource = self
        
        tableView.bounces = true
        
        // An old trick to force the table view to hide empty lines
        tableView.tableFooterView = UIView()
        
        searchField.allowsDeletingTokens = true
        searchField.addTarget(self, action: #selector(searchFieldDidTapReturn(_:)), for: .primaryActionTriggered)
        
        searchController.delegate = self
        
      
        composerView = ComposerVC()
        composerView.view.translatesAutoresizingMaskIntoConstraints = false
        addChild(composerView) // , targetView: view)
        viewForComposer.addSubview(composerView.view)
        composerView.view.leadingAnchor.constraint(equalTo: viewForComposer.safeAreaLayoutGuide.leadingAnchor)
            .isActive = true
        composerView.view.trailingAnchor.constraint(equalTo: viewForComposer.safeAreaLayoutGuide.trailingAnchor) .isActive = true
        composerView.view.topAnchor.constraint(equalTo: viewForComposer.safeAreaLayoutGuide.topAnchor) .isActive = true
        composerView.view.bottomAnchor.constraint(equalTo: viewForComposer.safeAreaLayoutGuide.bottomAnchor) .isActive = true
   
        viewForComposer.isHidden = true
   //     messageListVC.view.topAnchor.constraint(equalTo: view.topAnchor,constant: 70),
        
        // AlertLayoutGuide
  
        
        // Empty initial search to get all users
        searchController.search(term: nil) { error in
            if error != nil {
                self.update(for: .error)
            }
        }
        update(for: .loading)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }
    override func viewWillAppear(_ animated: Bool) {
        Screen_id = 0
    }
    func update(for state: State) {
        switch state {
        case .error:
            // TODO: error handling
            break
        case .searching:
            noMatchView.isHidden = true
            activityIndicator.stopAnimating()
            
            tableView.alpha = 1
          
        case .noUsers:
            noMatchView.isHidden = false
            activityIndicator.stopAnimating()
         
            tableView.alpha = 0

            alertImage.image = UIImage(systemName: "magnifyingglass")
            alertText.text = "No user matches these keywords..."
        case .loading:
            noMatchView.isHidden = true
            activityIndicator.startAnimating()
        
            tableView.alpha = 0
         
        
        case .selected:
            noMatchView.isHidden = false
            activityIndicator.stopAnimating()
        
            tableView.alpha = 0
         
        
            alertImage.image = nil
            alertText.text = "No chats here yet..."
        }
    }
    
    @objc func keyboardWillChangeFrame(notification: NSNotification) {
        guard
            let frame = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue,
            let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
            let curve = notification.userInfo![UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt
        else { return }
        
        let localFrame = view.convert(frame, from: nil)
        // message composer follows keyboard
        messageComposerBottomConstraint?.constant = -(view.bounds.height - localFrame.minY)
        
        UIView.animate(
            withDuration: duration,
            delay: 0.0,
            options: UIView.AnimationOptions(rawValue: curve),
            animations: { [weak self] in
                self?.view.layoutIfNeeded()
            }
        )
    }
    
    @objc func searchFieldDidTapReturn(_ sender: UISearchTextField) {
        sender.resignFirstResponder()
    }
    
    @IBAction func searchFieldDidChange(_ sender: UISearchTextField) {
        update(for: .loading)
        operation?.cancel()
        operation = DispatchWorkItem { [weak self] in
            self?.searchController.search(term: sender.text) { error in
                if error != nil {
                    self?.update(for: .error)
                }
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(throttleTime), execute: operation!)
    }
    
    @IBAction func addPersonTapped(_ sender: Any) {
        update(for: .searching)
    }
    
    @objc func openCreateGroupChat() {
        let storyboard = UIStoryboard(name: "Chat", bundle: .main)
        
        let createGroupController = storyboard.instantiateViewController(withIdentifier: "CrybAllMemberListVC")
            as! CrybAllMemberListVC
        createGroupController.searchController = searchController.client.userSearchController()
        
        navigationController?.pushViewController(createGroupController, animated: true)
    }
}

extension CrybChatUserSearchVC: ChatUserSearchControllerDelegate {
    func controller(_ controller: ChatUserSearchController, didChangeUsers changes: [ListChange<ChatUser>]) {
        tableView.beginUpdates()
        
        for change in changes {
            switch change {
            case let .insert(_, index: index):
                tableView.insertRows(at: [index], with: .automatic)
            case let .move(_, fromIndex: fromIndex, toIndex: toIndex):
                tableView.moveRow(at: fromIndex, to: toIndex)
            case let .update(_, index: index):
                tableView.reloadRows(at: [index], with: .automatic)
            case let .remove(_, index: index):
                tableView.deleteRows(at: [index], with: .automatic)
            }
        }
        
        tableView.endUpdates()
    }
    
    func controller(_ controller: DataController, didChangeState state: DataController.State) {
        if case .remoteDataFetched = state {
            print("\(users.count) users found")
            update(for: users.isEmpty ? .noUsers : .searching)
        }
    }
}

extension CrybChatUserSearchVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        users.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! UserCredentialsCell
        let user = users[indexPath.row]
        
        if let imageURL = user.imageURL {
            Nuke.loadImage(with: imageURL, into: cell.avatarView)
        }
        cell.avatarView.backgroundColor = view.tintColor
        cell.nameLabel.text = user.name ?? user.id
        
        if let lastActive = user.lastActiveAt {
            cell.descriptionLabel.text = "Last seen: " + formatter.string(from: lastActive)
        } else {
            cell.descriptionLabel.text = "Never seen"
        }
        
        if selectedUserIds.contains(user.id) {
            cell.accessoryImageView.image = UIImage(systemName: "checkmark.circle.fill")
        } else {
            cell.accessoryImageView.image = nil
        }
        
        cell.user = user
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        defer {
            tableView.deselectRow(at: indexPath, animated: true)
        }
        
        viewForComposer.isHidden = false
        let cell = tableView.cellForRow(at: indexPath) as! UserCredentialsCell
        guard cell.accessoryImageView.image == nil else {
            // The cell isn't selected
            // De-select user by tapping functionality was removed due to designer feedback
            return
        }
        
        // Select user
        cell.accessoryImageView.image = UIImage(systemName: "checkmark.circle.fill")
        let token = UISearchToken(
            icon: cell.avatarView.image?.resized(to: .init(width: 20, height: 20)),
            text: cell.user?.name ?? cell.user?.id ?? "NoName"
        )
        token.representedObject = cell.user
        searchField.replaceTextualPortion(of: searchField.textualRange, with: token, at: searchField.tokens.count)
      
        update(for: .selected)
        let client = searchController.client
        do {

            composerView.channelController = try client
                .channelController(
                    createDirectMessageChannelWith: selectedUserIds,
                    name: nil,
                    imageURL: nil,
                    extraData: [:]
                )
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        72
    }
    
    public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let bottomEdge = scrollView.contentOffset.y + scrollView.bounds.height
        guard bottomEdge >= scrollView.contentSize.height else { return }
        searchController.loadNextUsers()
    }
    
    public func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        // Hide keyboard on scroll
        view.endEditing(true)
    }
}



//@IBAction func btnBack(_ sender: Any) {
//
//    self.navigationController?.popViewController(animated: true)
//    //self.dismiss(animated: true, completion: nil)
//}
