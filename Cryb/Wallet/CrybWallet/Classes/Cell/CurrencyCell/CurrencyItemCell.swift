//
//  CurrencyItemCell.swift
//  Cryb
//
//  Created by kaushal panchal on 29/06/22.
//
import UIKit
import UIView_Shimmer

class CurrencyItemCell: UITableViewCell,ShimmeringViewProtocol {
    
    @IBOutlet weak var lblCurrencyName: UILabel!
    @IBOutlet weak var selectionImageview: UIImageView!
    
    var shimmeringAnimatedItems: [UIView] {
        [
            lblCurrencyName,
            selectionImageview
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
    
    func setupCellItem(model :CurrencyItem){
        self.lblCurrencyName.text = model.currencyName
        self.selectionImageview.isHidden = !(model.isSelected ?? false)
    }
}
