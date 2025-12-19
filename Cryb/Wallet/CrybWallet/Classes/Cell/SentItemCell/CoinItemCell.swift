//
//  CoinItemCell.swift
//  Wallet
//
//  Created by kaushal panchal on 31/03/22.
//

import UIKit
import UIView_Shimmer

class CoinItemCell: UITableViewCell,ShimmeringViewProtocol {

    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblCoinNetwork: UILabel!
    @IBOutlet weak var lblBalance: UILabel!
    @IBOutlet weak var lblAppID: UILabel!
    @IBOutlet weak var coinImageview: UIImageView!
    @IBOutlet weak var coin24hrChangeLabel: UILabel!
    
    var shimmeringAnimatedItems: [UIView] {
          [
            lblName,
            lblCoinNetwork,
            lblBalance,
            lblAppID,
            coinImageview,
            coin24hrChangeLabel
          ]
      }
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func setupCellItem(model :TokenItem){
        if let tokenBalance = model.tokenbalance {
            self.lblAppID.text = "\(tokenBalance.roundToDecimal(4)) \(model.token ?? "")"
        } else {
            self.lblAppID.text = "\(model.token ?? "")"
        }
        self.lblBalance.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "")\(model.marketValue?.roundToDecimal(4) ?? 0)"
        self.lblName.text = model.name
     
        self.lblCoinNetwork.text = "\(model.network!)"
        self.coinImageview.kf.setImage(with: URL(string: ApiManager.shared.getImageUrl(imageID: model.imageId ?? 0)))
        if let coin24Hourchange = model.coin24hrChange {
            self.coin24hrChangeLabel.text = "\(coin24Hourchange.roundToDecimal(2))%"
            self.coin24hrChangeLabel.textColor = coin24Hourchange > 0 ? UIColor(red: 0.0, green: 128.0/255.0, blue: 0.0, alpha: 1.0) : .red
        }else
        {
            self.coin24hrChangeLabel.text = ""
        }
     
    }
}
