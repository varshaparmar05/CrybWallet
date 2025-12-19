//
//  NFTCell.swift
//  CrybWallet
//
//  Created by kaushal panchal on 12/05/22.
//

import UIKit

class NFTCell: UICollectionViewCell {
    @IBOutlet weak var lblNFTName: UILabel!
    @IBOutlet weak var lblNFTCoin: UILabel!
    @IBOutlet weak var imgNFTimageview: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    func setupCellItem(model :NFTItem){
        lblNFTName.text = model.name
        lblNFTCoin.text = "\(model.symbol ?? "") \(model.contractType ?? "")"
        if let metadata = model.metadata {
            let dict = metadata.toJSON() as? [String:AnyObject]
            if let imageUrl = dict?["image"] as? String {
                self.imgNFTimageview.kf.setImage(with: URL(string: imageUrl))
            }
        }
    }
}
