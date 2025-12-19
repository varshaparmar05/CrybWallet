//
//  CrybPrivateChatVC.swift
//  Cryb
//
//  Created by Varsha Parmar on 16/06/22.
//

import UIKit
import Atlantis
import StreamChat
import StreamChatUI
import UIKit


class CrybPrivateChatVC: ChatChannelListVC, EventsControllerDelegate {
    /// The `UIButton` instance used for navigating to new channel screen creation.
  
    lazy var createChannelButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: "plus.message")!, for: .normal)
        return button
    }()
    lazy var backButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage.init(named: "ic_leftArc"), for: .normal)
        return button
    }()
    lazy var hiddenChannelsButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: "archivebox")!, for: .normal)
        return button
    }()
    
    @IBOutlet weak var viewff: UIView!
    let eventsController = ChatService.shared.chatClient.eventsController()
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
     
        self.title = "Private Chat"
        eventsController.delegate = self
        self.navigationItem.setHidesBackButton(true, animated: false)
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: backButton)
        navigationController?.navigationBar.topItem?.backButtonTitle = " "
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(customView: hiddenChannelsButton),
            UIBarButtonItem(customView: createChannelButton)
        ]
      
        backButton.addTarget(self, action: #selector(didTapBackToPrivateChat), for: .touchUpInside)
        createChannelButton.addTarget(self, action: #selector(didTapCreateNewChannel), for: .touchUpInside)
        hiddenChannelsButton.addTarget(self, action: #selector(didTapHiddenChannelsButton), for: .touchUpInside)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Screen_id = 0
    }
    
    @objc private func didTapCreateNewChannel(_ sender: Any) {
        let vc = CrybChatUserSearchVC.instantiate(fromAppStoryboard: .Chat) as CrybChatUserSearchVC
        vc.searchController = ChatService.shared.chatClient.userSearchController()
        //self.present(vc, animated: true, completion: nil)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @objc private func didTapBackToPrivateChat(_ sender: Any) {
        Screen_id = 1
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc private func didTapHiddenChannelsButton(_ sender: Any) {
        let channelListVC = HiddenChannelListVC()
        channelListVC.controller = controller
            .client
            .channelListController(
                query: .init(
                    filter: .and(
                        [
                            .containMembers(userIds: [controller.client.currentUserId!]),
                            .equal(.hidden, to: true)
                            
                        ]
                        
                    )
                )
            )
        navigationController?.pushViewController(channelListVC, animated: true)
    }
    
    var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
    
    var didSelectChannel: ((ChatChannel) -> Void)?
    var selectedChannel: ChatChannel? {
        didSet {
            if selectedChannel != oldValue, let channel = selectedChannel {
                
              //  let myViewController: SecondViewController? = SecondViewController(nibName: "SecondViewController", bundle: nil)

                
                didSelectChannel?(channel)
            }
        }
    }
    
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if isPad {
            let channel = controller.channels[indexPath.row]
            selectedChannel = channel
            return
        }
        
        super.collectionView(collectionView, didSelectItemAt: indexPath)
    }
    
    override func controller(_ controller: DataController, didChangeState state: DataController.State) {
        super.controller(controller, didChangeState: state)
        
        if isPad && (state == .remoteDataFetched || state == .localDataFetched) {
            guard let channel = self.controller.channels.first else { return }
            selectedChannel = channel
        }
    }
    
    override func controller(_ controller: ChatChannelListController, didChangeChannels changes: [ListChange<ChatChannel>]) {
        super.controller(controller, didChangeChannels: changes)
        
        guard isPad else { return }
        guard let selectedChannel = selectedChannel else { return }
        guard let selectedChannelRow = controller.channels.firstIndex(of: selectedChannel) else {
            return
        }
        
        let selectedItemIndexPath = IndexPath(row: selectedChannelRow, section: 0)
        
        collectionView.selectItem(
            at: selectedItemIndexPath,
            animated: false,
            scrollPosition: .centeredHorizontally
        )
    }
   
    func eventsController(_ controller: EventsController, didReceiveEvent event: Event) {
        if let newMessageEvent = event as? MessageNewEvent {
            // This is a DemoApp integration test to make sure there are no deadlocks when
            // accessing CoreDataLazy properties from the EventsController.delegate
            _ = newMessageEvent.message.author
        }
    }
}

class HiddenChannelListVC: CrybPrivateChatVC {
    override func setUpAppearance() {
        super.setUpAppearance()
        
        title = "Hidden Channels"
        navigationItem.leftBarButtonItem = nil
    }
}
class CustomChannelVC: ChatChannelVC {
    override func viewDidLoad() {
        super.viewDidLoad()
    }
}

