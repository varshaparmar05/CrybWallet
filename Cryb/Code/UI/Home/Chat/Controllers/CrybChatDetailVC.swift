//
//  CrybChatDetailVC.swift
//  Cryb
//
//  Created by Varsha Parmar on 13/06/22.
//

import UIKit
import StreamChat
protocol CrybChatDetailVCVCProtocol {
    func dismissViewAfterMemberlistSelection(channel:ChatChannelController)
    func dismissViewForPinnedMessageSelection(channel:ChatChannelController)
}
class CrybChatDetailVC: UIViewController {
    var delegate:CrybChatDetailVCVCProtocol?
    var channel:ChatChannelController!
    @IBOutlet weak var memberDetailView: UIView!
    @IBOutlet weak var pinDetailView: UIView!
    @IBOutlet weak var leaveDetailView: UIView!
    @IBOutlet weak var threadDetailView: UIView!
    @IBOutlet weak var viewLeaveChat: UIView!
    @IBOutlet weak var btnEdit: UIButton!
    @IBOutlet weak var lblname: UILabel!
    @IBOutlet weak var lblmute: UILabel!
    @IBOutlet weak var lbldescription: UILabel!
    var userstore :UserStore!
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
        self.lblname.text = "#\(channel?.channel?.name ?? "")"
      //  IQKeyboardManager.shared.enable = false
  
    }
    override func viewDidLayoutSubviews() {
        DispatchQueue.main.async {
            self.addBorderGradient(to: self.memberDetailView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
            self.addBorderGradient(to: self.pinDetailView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
            self.addBorderGradient(to: self.leaveDetailView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
            self.addBorderGradient(to: self.threadDetailView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
            self.addBorderGradient(to: self.viewLeaveChat, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
        }
        
    }
    @IBAction func clickEditChannel(_ sender: Any) {
        let ac = UIAlertController(title: "Enter Description", message: nil, preferredStyle: .alert)
        ac.addTextField(configurationHandler: { textField in
            textField.keyboardType = .numberPad
        })
        let submitAction = UIAlertAction(title: "Confirm", style: .default) { [unowned ac] _ in
            if let answer = ac.textFields?[0], answer.text?.trimmingCharacters(in: .whitespacesAndNewlines).count ?? 0 > 0 {

//
//                channel.updateChannel(name: nil, imageURL: nil, team: nil, extraData: ["TEXT": answer.text]) { error in
//                    if let error = error {
//
//                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
//                    } else {
//                        lbldescription.text = answer.text
//
//                    }
//                }
            }


        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) { _ in  }
        ac.addAction(cancelAction)
        ac.addAction(submitAction)

        present(ac, animated: true)
    }
    
    @IBAction func clickMemeberlist(_ sender: Any) {
        self.dismiss(animated: true) {
            self.delegate?.dismissViewAfterMemberlistSelection(channel: self.channel)
        }
    }
    
    @IBAction func clickPinnedlist(_ sender: Any) {
        self.dismiss(animated: true) {
            self.delegate?.dismissViewForPinnedMessageSelection(channel: self.channel)
        }
    }
    @IBAction func clickThreadlist(_ sender: Any) {
        self.dismiss(animated: true) {
            self.delegate?.dismissViewAfterMemberlistSelection(channel: self.channel)
        }
    }
    @IBAction func clickLeave(_ sender: Any) {
        let userID : UserId = userstore.user?.id ?? ""
        
        
        
        let alert = UIAlertController(title: "Are you sure you want to leave this channel?", message: "", preferredStyle: .alert);
        alert.addAction(UIAlertAction(title: "Confirm", style: .destructive, handler: { [self] _ in
            let selectedUserIds: Set<UserId> = [userID]
            channel.removeMembers(userIds: selectedUserIds) { [unowned self] error in
                if let error = error {
                    
                    self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                } else {
                    self.showAlertMessage(vc: self, titleStr: appName, messageStr: "Removed")
                }
            }
        }))
        self.present(alert, animated: true, completion: nil)
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) { _ in  }
        alert.addAction(cancelAction)
      
       
      
    }
    @IBAction func clickmuteunmute(_ sender: Any) {
        
        if let muteObject = channel.channel?.isMuted  {
            if muteObject == true {
                channel.unmuteChannel { [self] error in
                    if let error = error {
                       // self.rootViewController.presentAlert(title: "Couldn't unmute channel \(cid)", message: "\(error)")
                    }else
                    {
                        lblmute.text = "Mute Channel"
                    }
                }
            }else
            {
                channel.muteChannel { [self] error in
                    if let error = error {
                       
                       // self.rootViewController.presentAlert(title: "Couldn't mute channel \(cid)", message: "\(error)")
                    }
                    else
                    {
                        lblmute.text = "Unmute Channel"
                    }
                }
            }
        }
 
    }


    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
extension CrybChatDetailVC: PanModalPresentable {

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .darkContent
    }

    var panScrollable: UIScrollView? {
        return nil
    }

    var longFormHeight: PanModalHeight {
        return .contentHeight(550)
    }
    
    var shortFormHeight: PanModalHeight {
        return .contentHeight(500)
    }

    var anchorModalToLongForm: Bool {
        return true
    }
}
