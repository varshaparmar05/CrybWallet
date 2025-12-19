//
//  MessageCell.swift
//  Cryb
//
//  Created by Varsha Parmar on 13/06/22.
//

import UIKit
import StreamChat

class MessageCell: UITableViewCell {
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var lblRectioncount: UILabel!
    @IBOutlet weak var lblNamimg: UILabel!
    @IBOutlet weak var detailname: UILabel!
    @IBOutlet weak var imgUser: UIImageView!
    @IBOutlet weak var imgOnline: UIImageView!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var btnMoreAction: UIButton!
    var model : ChatMessage!
    var vc = CrybchatPinnedMessageVC()
    var channel:ChatChannelController!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    func setDefaultImage(name: String) {
        lblNamimg.text = String(name[name.startIndex])
        lblNamimg.backgroundColor = pickColor(alphabet: name[name.startIndex])
        lblNamimg.isEnabled = true
        lblNamimg.layer.masksToBounds = true
   
        
    }
    func setupCellItem(){
       
        
        
        if let name = model.author.name , name != ""{
            self.name.text = name
            self.setDefaultImage(name: name)
        }else
        {
            self.name.text = "Cryb"
            self.setDefaultImage(name: "Cryb")
        }
      
        
        self.detailname?.text = model.text
   //     self.detailname?.textColor = model.author.isOnline ? .systemGreen : .lightGray
       // let allcoutnt = model.reactionScores[0]
        self.lblRectioncount.text = "❤️  12"
        self.lblDate.text = model.updatedAt.timeAgo
        self.imgUser.layer.cornerRadius = 25
        self.imgUser.backgroundColor = .lightGray
        if model.author.imageURL?.path == nil {
            lblNamimg.isHidden = false
            imgUser.isHidden = true


        }else
        {
            imgUser.isHidden = false
            lblNamimg.isHidden = true
            self.imgUser.kf.setImage(with: model.author.crybAvatarUrl)
        }

       
    }
    
}
