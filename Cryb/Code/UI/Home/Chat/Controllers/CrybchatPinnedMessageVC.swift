//
//  CrybchatPinnedMessageVC.swift
//  Cryb
//
//  Created by Varsha Parmar on 13/06/22.
//

import StreamChat
import UIKit

class CrybchatPinnedMessageVC: UIViewController,UITableViewDelegate,UITableViewDataSource {
    
    @IBOutlet weak var lblMembecount: UILabel!
    var channel:ChatChannelController!
    @IBOutlet weak var lblname: UILabel!
    
    var listMember = [ChatMessage]()
    @IBOutlet weak var MessageListTableview    : UITableView!
    {
        didSet {
            MessageListTableview.register(UINib(nibName: "MessageCell", bundle: nil), forCellReuseIdentifier: "MessageCell")
          
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
     
//        MessageListTableview.estimatedRowHeight = 90
//        MessageListTableview.rowHeight = UITableView.automaticDimension
        self.setupUI()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden =  true
    }
    @IBAction func clickBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    private func setupUI(){
        listMember = channel.channel!.pinnedMessages
        lblMembecount.text = "\(listMember.count) Messages"
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        (listMember.count)
        
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let member = listMember[indexPath.row]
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
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 90
    }
}
