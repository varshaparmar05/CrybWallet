//
//  RecipientsTableViewCell.swift
//  Wallet
//
//  Created by kaushal panchal on 04/04/22.
//

import UIKit

class RecipientsTableViewCell: UITableViewCell {
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var coinIconImageview: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    func setupCellItem(model :RecentSearchAddress){
        self.addressLabel.text = model.address.tokenAddressFormate()
        self.coinIconImageview.kf.setImage(with: URL(string: ApiManager.shared.getImageUrl(imageID: model.coinImageID )))
    }
    func setupNFTCellItem(model :RecentNFTAddress){
        self.addressLabel.text = model.address.tokenAddressFormate()
        self.coinIconImageview.kf.setImage(with: URL(string: model.image))
    }
}
