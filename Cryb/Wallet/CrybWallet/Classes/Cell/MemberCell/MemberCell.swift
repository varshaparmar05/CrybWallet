//
//  MemberCell.swift
//  Cryb
//
//  Created by Varsha Parmar on 08/06/22.
//

import UIKit
import StreamChat
import Kingfisher



class MemberCell: UITableViewCell {
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var lblNamimg: UILabel!
    @IBOutlet weak var detailname: UILabel!
    @IBOutlet weak var imgUser: UIImageView!
    @IBOutlet weak var imgOnline: UIImageView!
    @IBOutlet weak var btnMoreAction: UIButton!
    var modelobject : ChatUser!
    var vc = CrybChatMemberListVC()
    var channel:ChatChannelController!
    var memberListController: ChatChannelMemberListController!
    //   @IBOutlet weak var coinIconImageview: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func setupCellItem(model : ChatUser){
       
        if let name1 = model.name , name1 != "" {
            self.name.text = model.name
          
        }else
        {
            self.name.text = "Cryb"
           
        }
      
        self.name.setDefaultImage(name: self.name.text!)
        
        self.detailname?.text = createMemberOnlineStatusInfoString(for: model)
        self.detailname?.textColor = model.isOnline ? .systemGreen : .lightGray
        
        self.imgOnline.layer.cornerRadius = 5
        self.imgUser.layer.cornerRadius = 25
        self.imgUser.backgroundColor = .lightGray
        if model.crybAvatarUrl?.path == nil {
            lblNamimg.isHidden = false
            imgUser.isHidden = true
           
           
        }else
        {
            imgUser.isHidden = false
            lblNamimg.isHidden = true
            self.imgUser.kf.setImage(with: model.crybAvatarUrl)
        }
       
        if model.isOnline {
            self.imgOnline.isHidden = false
        }else
        {
            self.imgOnline.isHidden = true
        }
      
       
    }
    

    
}
