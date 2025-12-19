//
//  ChatMessageSearchVC.swift
//  Cryb
//
//  Created by Parth Mangi on 28/06/22.
//

import Foundation
import Nuke
import StreamChat
import StreamChatUI
import UIKit


class ChatMessageSearchVC: UIViewController {
    
    enum ChatMessageSearchState {
        case searching, loading, noMessages, selected, error
    }
    
    @IBOutlet var noMatchView: UIView!
    @IBOutlet var searchFieldStack: UIStackView!
    @IBOutlet var searchField: UISearchTextField!
    @IBOutlet var activityIndicator: UIActivityIndicatorView!
    @IBOutlet var mainStackView: UIStackView!
    @IBOutlet var alertView: UIView!
    @IBOutlet var alertImage: UIImageView!
    @IBOutlet var alertText: UILabel!
    @IBOutlet var cancelSearchButton : UIButton!
    @IBOutlet weak var tableView: UITableView! {
        didSet {
            tableView.register(UINib(nibName: "MessageCell", bundle: nil), forCellReuseIdentifier: "MessageCell")
            //   tableView.estimatedRowHeight = 100
        }
    }
    var messageComposerBottomConstraint: NSLayoutConstraint?
    
    var searchController: ChatMessageSearchController!
    var channel:ChatChannelController!
    var messages = [ChatMessage]()
    
    var selectedMessageIds: Set<String> {
        Set(searchField.tokens.compactMap { ($0.representedObject as? ChatMessage)?.id })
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
        setupUI()
        tableView.delegate = self
        tableView.dataSource = self
        tableView.bounces = true
        tableView.estimatedRowHeight = 90
        tableView.rowHeight = UITableView.automaticDimension
        
        // An old trick to force the table view to hide empty lines
        tableView.tableFooterView = UIView()
        
        searchField.becomeFirstResponder()
        searchField.allowsDeletingTokens = true
        searchField.addTarget(self, action: #selector(searchFieldDidTapReturn(_:)), for: .primaryActionTriggered)
        searchController.delegate = self
        
        // Empty initial search to get all users
        searchController.search(text: "") { error in
            if error != nil {
                self.update(for: .error)
            }
        }
        update(for: .loading)
    }
    
    private func setupUI(){
        messages = channel.messages.map({$0})
        print("\(messages.count) Messages")
    }
    
    func update(for state: ChatMessageSearchState) {
        switch state {
        case .error:
            // TODO: error handling
            break
        case .searching:
            noMatchView.isHidden = true
            activityIndicator.stopAnimating()
            
            tableView.alpha = 1
          
        case .noMessages:
            noMatchView.isHidden = false
            activityIndicator.stopAnimating()
         
            tableView.alpha = 0

            alertImage.image = UIImage(systemName: "magnifyingglass")
            alertText.text = "No messages matches these keywords..."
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

    
    @objc func searchFieldDidTapReturn(_ sender: UISearchTextField) {
        sender.resignFirstResponder()
    }
    
    @IBAction func searchFieldDidChange(_ sender: UISearchTextField) {
        update(for: .loading)
        operation?.cancel()
        operation = DispatchWorkItem { [weak self] in
            guard let serchText = sender.text else { return }
            self?.searchController.search(text: serchText) { error in
                if error != nil {
                    self?.update(for: .error)
                }
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(throttleTime), execute: operation!)
    }
    
    @IBAction func cancelSearch(_ sender : UIButton) {
        self.view.endEditing(true)
        self.dismiss(animated: true)
    }
}

extension ChatMessageSearchVC: ChatMessageSearchControllerDelegate {
    func controller(_ controller: ChatMessageSearchController, didChangeMessages changes: [ListChange<ChatMessage>]) {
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
            print("\(messages.count) messages found")
            update(for: messages.isEmpty ? .noMessages : .searching)
        }
    }
}

extension ChatMessageSearchVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        messages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let member = messages[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: MessageCell.self), for: indexPath) as! MessageCell
        cell.selectionStyle = .none
        cell.model = member
        cell.channel = channel
        cell.setupCellItem()
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if indexPath.section == tableView.numberOfSections - 1,
           indexPath.row == tableView.numberOfRows(inSection: indexPath.section) - 1 {
            // memberListController.loadNextMembers()
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        tableView.deselectRow(at: indexPath, animated: true)
//        update(for: .selected)
    }

    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let bottomEdge = scrollView.contentOffset.y + scrollView.bounds.height
        guard bottomEdge >= scrollView.contentSize.height else { return }
        searchController.loadNextMessages()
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
