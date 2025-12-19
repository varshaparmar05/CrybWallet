//
//  TransactionListCell.swift
//  Wallet
//
//  Created by kaushal panchal on 31/03/22.
//

import UIKit
import UIView_Shimmer

enum TransactionType:String {
case bought,sent, failed,received,processing,confirmed
    
}
enum TransactionImage:String {
    case Receive = "ic_received"
    case Sent = "ic_send"
    case Bought = "Group 6067"

}

class TransactionListCell: UITableViewCell ,ShimmeringViewProtocol{

    @IBOutlet weak var coinNameLabel: UILabel!
    @IBOutlet weak var coinTransactionValueLabel: UILabel!
    @IBOutlet weak var coinTransactionAmountLabel: UILabel!
    @IBOutlet weak var coinStatusImageview: UIImageView!
    @IBOutlet weak var coinStatusLabel: UILabel!
    
    
    var shimmeringAnimatedItems: [UIView] {
          [
            coinNameLabel,
            coinTransactionValueLabel,
            coinTransactionAmountLabel,
            coinStatusImageview,
            coinStatusLabel
          ]
      }
    
    override func awakeFromNib() {
        self.selectionStyle = .none
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func setupCellItem(item :Row){
        self.coinNameLabel.text = item.createdAt?.changeFormat()
        self.coinStatusLabel.text = item.transactionType
        self.coinTransactionAmountLabel.text = "\(item.coinSymbol!) \(item.amount?.roundToDecimal(4) ?? 0.0)"
        self.coinTransactionValueLabel.text = item.transactionStatus
        
        switch item.transactionType?.lowercased() {
            case TransactionType.received.rawValue:
                self.coinStatusImageview.image = UIImage(named: TransactionImage.Receive.rawValue)
                self.coinStatusLabel.textColor = UIColor(red: 0.0/255.0, green: 164.0/255.0, blue: 120.0/255.0, alpha: 1.0)
                self.coinTransactionAmountLabel.textColor = UIColor(red: 0.0/255.0, green: 164.0/255.0, blue: 120.0/255.0, alpha: 1.0)
            break
            case TransactionType.bought.rawValue:
                self.coinStatusImageview.image = UIImage(named: TransactionImage.Bought.rawValue)//
                self.coinStatusLabel.textColor = UIColor(red: 37.0/255.0, green: 115.0/255.0, blue: 194.0/255.0, alpha: 1.0)
                self.coinTransactionAmountLabel.textColor = UIColor(red: 37.0/255.0, green: 115.0/255.0, blue: 194.0/255.0, alpha: 1.0)
            break
            case TransactionType.sent.rawValue:
                self.coinStatusImageview.image = UIImage(named: TransactionImage.Sent.rawValue)
                self.coinStatusLabel.textColor = UIColor(red: 243.0/255.0, green: 186.0/255.0, blue: 44.0/255.0, alpha: 1.0)
                self.coinTransactionAmountLabel.textColor = UIColor(red: 243.0/255.0, green: 186.0/255.0, blue: 44.0/255.0, alpha: 1.0)
            break
            case TransactionType.processing.rawValue:
                self.coinStatusLabel.textColor = UIColor.darkGray
                self.coinTransactionAmountLabel.textColor = UIColor.darkGray
            break
        case TransactionType.failed.rawValue:
                self.coinStatusLabel.textColor = .red
                self.coinTransactionAmountLabel.textColor = .red
            break
        default:
            break
        }
    }
}
