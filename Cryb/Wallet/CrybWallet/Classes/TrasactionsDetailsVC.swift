//
//  TrasactionsDetailsVC.swift
//  CrybWallet
//
//  Created by kaushal panchal on 16/04/22.
//

import UIKit
import SafariServices
import UIView_Shimmer

class TrasactionsDetailsVC: UIViewController,SFSafariViewControllerDelegate {
    @IBOutlet weak var imgCoin: UIImageView!
    @IBOutlet weak var lblConfirmation: UILabel!
    @IBOutlet weak var lblBalance: UILabel!
    @IBOutlet weak var lblUSDAmount: UILabel!
    @IBOutlet weak var lblTransactionStatus: UILabel!
    @IBOutlet weak var lblTransactionId: UILabel!
    @IBOutlet weak var lblFromAddress: UILabel!
    @IBOutlet weak var lblToAddress: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblCoinNetworkFee: UILabel!
    @IBOutlet weak var lblUSDNetworkFee: UILabel!
    @IBOutlet weak var lblFinalAmount: UILabel!
    @IBOutlet weak var lblUSDFinalAmount: UILabel!
    @IBOutlet weak var moreDetailButton: UIButton!
    @IBOutlet weak var lblNetworkName: UILabel!
    var txnHash = String()
    var dictRates : [String :Any]?
    let viewModel = TransactionListingViewModel()
    var selectedTransaction : Txn!
    var transactionId = String()
    let exchangviewModel = CoinExchangeViewModel()
    
    @IBOutlet weak var backgroundContentView    : UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        moreDetailButton.isEnabled = false
        moreDetailButton.alpha = 0.6
        
        if let def = UserDefaults.standard.object(forKey: "AllExchangeRate") as? Data{
            self.dictRates = try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(def) as? [String :Any]
        } else {
            exchangviewModel.CallExchange()
        }
        // Do any additional setup after loading the view.
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        view.setTemplateWithSubviews(true, viewBackgroundColor: .systemBackground)
        self.callTransactionDetailAPI()
    }
    
    //MARK: Private API call------------------------------
    //Setup call
    func setupInital(){
        lblDate.text =  selectedTransaction.createdAt?.changeFormat()
        lblBalance.text = "\(selectedTransaction.amount?.roundToDecimal(4) ?? 0.0) \(selectedTransaction.coinSymbol!)"
        lblNetworkName.text = selectedTransaction.transactionNetwork
        var coinname = ""
        var coinSymbol = ""
        switch selectedTransaction.transactionNetwork?.lowercased() {
        case "ERC-20".lowercased():
            coinname = "ethereum"
            if coinname == "etherium" {
                coinname = "ethereum"
            }
            coinSymbol = "ETH"
            break
        case "BEP-20".lowercased():
            coinname = "binancecoin"
            coinSymbol = "BNB"
            break
        case "POLY-20".lowercased():
            coinname = "matic-network"
            coinSymbol = "MATIC"
            break
                
            case "SOL-20".lowercased():
                coinname = "solana"
                coinSymbol = "SOL"
               
                break
        default:
            coinname = selectedTransaction.tokenApiId ?? ""
            coinSymbol = selectedTransaction.coinSymbol ?? ""
            break
        }
        // logic for calculate network fees
        if let dictrates = dictRates, let keyDictObj =  dictrates[coinname], let keyDict = keyDictObj as? [String :Any]
        {
            if let amount = keyDict[UserDefaultManager.shared.defaultCurrency?.currencyKey ?? ""]
            {
                let bb = amount as! Double
                if let fee =  selectedTransaction!.txnReceipt?.networkFee {
                    let calculatedfee = fee * bb
                    lblCoinNetworkFee.text = String(format: "%5f", fee) + " \(coinSymbol)"
                    lblUSDNetworkFee.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "") \(String(format: "%5f", calculatedfee))"
                } else {
                    lblCoinNetworkFee.text = ""
                    lblUSDNetworkFee.text = ""
                }
            }
        }
        // Logic for calculate total value
        if let dictrates = dictRates, let keyDictObj =  dictrates[selectedTransaction.tokenApiId ?? ""], let keyDict = keyDictObj as? [String :Any] {
            if let amount = keyDict[UserDefaultManager.shared.defaultCurrency?.currencyKey ?? ""] {
                let bb = amount as! Double
                let amntIndouble = Double(selectedTransaction.amount!)
                let calculated = bb.roundToDecimal(4) * amntIndouble
                lblUSDAmount.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "") \(calculated.roundToDecimal(4))"
                lblUSDFinalAmount.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "") \(calculated.roundToDecimal(4))"
            }
        }
        
        lblFinalAmount.text = "\(selectedTransaction.amount?.roundToDecimal(4) ?? 0.0) \(selectedTransaction.coinSymbol!)"
        lblTransactionId.text = selectedTransaction.transactionId?.tokenAddressFormate()
        lblToAddress.text = selectedTransaction.toWallet?.tokenAddressFormate()
        lblFromAddress.text =   selectedTransaction.fromWallet?.tokenAddressFormate()
        
        lblConfirmation.text = selectedTransaction.transactionStatus
        lblTransactionStatus.text = selectedTransaction.transactionType
        
        switch selectedTransaction.transactionType?.lowercased() {
        case "received":
            lblTransactionStatus.textColor = UIColor(red: 0.0/255.0, green: 164.0/255.0, blue: 120.0/255.0, alpha: 1.0)
            break
        case "bought":
            lblTransactionStatus.textColor = UIColor(red: 37.0/255.0, green: 115.0/255.0, blue: 194.0/255.0, alpha: 1.0)
            break
        case "sent":
            lblTransactionStatus.textColor = UIColor(red: 243.0/255.0, green: 186.0/255.0, blue: 44.0/255.0, alpha: 1.0)
            break
        case "processing":
            lblTransactionStatus.textColor = UIColor.darkGray
            break
        case "failed":
            lblTransactionStatus.textColor = .red
            break
        default:
            break
        }
        
        switch selectedTransaction.transactionStatus {
        case "Processing":
            lblConfirmation.textColor = UIColor(red: 247.0/255.0, green: 147.0/255.0, blue: 26.0/255.0, alpha: 1.0)
            moreDetailButton.isEnabled = false
            moreDetailButton.alpha = 0.6
            break
        case "Confirmed":
            lblConfirmation.textColor = UIColor(red: 0.0, green: 164.0/255.0, blue: 120.0/255.0, alpha: 1.0)
            moreDetailButton.isEnabled = true
            moreDetailButton.alpha = 1.0
            break
        case "Failed":
            lblConfirmation.textColor = UIColor(red: 255.0, green: 0.0, blue: 0.0, alpha: 1.0)
            moreDetailButton.isHidden = true
            break
        default:
            break
        }
        self.imgCoin.kf.setImage(with: URL(string: ApiManager.shared.getImageUrl(imageID: selectedTransaction.imageId ?? 0)))
        view.setTemplateWithSubviews(false)
    }
    //MARK- API CALL------------------------------------------------------------
    private func callTransactionDetailAPI() {
        var requestParams = [String: Any]()
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["transactionId"] = transactionId
        SwiftLoader.show(vc: self)
        viewModel.callTransactionDetail(with: requestParams) { [self] response in
            SwiftLoader.hide()
            
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let tokens = resultData.result?.txn {
                        self.selectedTransaction = tokens
                        self.setupInital()
                    }
                }
                
                case .failure(let error):
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                    break
                
            }
        }
    }
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func moreDetailsTapped(_ sender: Any) {
        if let exxploreUrl = selectedTransaction.explorerUrl {
            guard let url = URL(string: exxploreUrl) else { return }
            let controller = SFSafariViewController(url: url)
            controller.delegate = self
            self.present(controller, animated: true, completion: nil)
        }
    }
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true, completion: nil)
    }
}
