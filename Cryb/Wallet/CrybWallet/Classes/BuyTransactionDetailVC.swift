//
//  BuyTransactionDetailVC.swift
//  CrybWallet
//
//  Created by kaushal panchal on 21/04/22.
//

import UIKit
import SafariServices
import EasyTipView
import UIView_Shimmer

class BuyTransactionDetailVC: UIViewController,SFSafariViewControllerDelegate {
    @IBOutlet weak var imgCoin: UIImageView!
    @IBOutlet weak var lblConfirmation: UILabel!
    @IBOutlet weak var lblBalance: UILabel!
    @IBOutlet weak var lblUSDAmount: UILabel!
    @IBOutlet weak var lblTransactionStatus: UILabel!
    @IBOutlet weak var lblTransactionId: UILabel!
    @IBOutlet weak var lblFromAddress: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblCoinNetworkFee: UILabel!
    @IBOutlet weak var lblUSDNetworkFee: UILabel!
    @IBOutlet weak var lblFinalAmount: UILabel!
    @IBOutlet weak var lblUSDFinalAmount: UILabel!
    @IBOutlet weak var infoButton: UIButton!
    @IBOutlet weak var moreDetailButton: UIButton!
    @IBOutlet weak var lblNetworkName: UILabel!

    var txnHash = String()
    let viewModel = TransactionListingViewModel()
    var selectedTransaction : Txn!
    var transactionId = String()
    var tipView = EasyTipView(text: "")
    var dictRates : [String :Any]?
    @IBOutlet weak var backgroundContentView    : UIView!
    
    var preferences = EasyTipView.Preferences()
    override func viewDidLoad() {
        super.viewDidLoad()
        moreDetailButton.isEnabled = false
        moreDetailButton.alpha = 0.6
        // Do any additional setup after loading the view.
        view.setTemplateWithSubviews(true, viewBackgroundColor: .systemBackground)
        setupUI()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let def = UserDefaults.standard.object(forKey: "AllExchangeRate") as? Data {
            self.dictRates = try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(def) as? [String :Any]
        }
    }
    private func setupUI(){
        self.callTransactionDetailAPI()
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        preferences.drawing.font = UIFont(name: "Karla-Regular", size: 13)!
        preferences.drawing.foregroundColor = .white
        preferences.drawing.backgroundColor =  UIColor(red: 86.0/255.0, green: 117.0/255.0, blue: 235.0/255.0, alpha: 1.0)
        preferences.drawing.arrowPosition = EasyTipView.ArrowPosition.top
        preferences.drawing.textAlignment = .left
        preferences.animating.dismissOnTap = true
        tipView = EasyTipView(text: "Provider fee\nNetwork/exchange fee\nPlatform fee", preferences: preferences)
        let gesture = UITapGestureRecognizer(target: self, action:  #selector(self.checkAction))
        self.view.addGestureRecognizer(gesture)
        
    }
    //MARK:- Private API call------------------------------
    //Setup call
    func setupInital()
    {
        
        lblDate.text =  selectedTransaction.createdAt?.changeFormat()
        lblBalance.text = "\(selectedTransaction.amount?.roundToDecimal(4) ?? 0.0) \(selectedTransaction.coinSymbol!)"
        let coinname = selectedTransaction.tokenApiId!
        lblNetworkName.text = selectedTransaction.transactionNetwork
        if let dictrates = dictRates, let keyDictObj =  dictrates[coinname], let keyDict = keyDictObj as? [String :Any]
        {
            if let amount = keyDict[UserDefaultManager.shared.defaultCurrency?.currencyKey ?? ""] {
                let bb = amount as! Double
                let amntIndouble = Double(selectedTransaction.amount!)
                let calculated = bb * amntIndouble
                lblUSDAmount.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "") \(calculated.roundToDecimal(4) )"
                lblUSDFinalAmount.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "") \(calculated.roundToDecimal(4) )"
            }
        }
        
        lblFinalAmount.text = "\(selectedTransaction.amount?.roundToDecimal(4) ?? 0.0) \(selectedTransaction.coinSymbol!)"
        lblTransactionId.text = selectedTransaction.transactionId?.tokenAddressFormate()
        lblFromAddress.text =   selectedTransaction.fromWallet?.tokenAddressFormate()
        if let fee = selectedTransaction!.txnReceipt?.webhookData?.totalFeeInFiat{
            lblCoinNetworkFee.text = "\(UserDefaultManager.shared.defaultCurrency?.currencyName ?? "") \(fee)"
        }
        lblConfirmation.text = selectedTransaction.transactionStatus
        lblTransactionStatus.text = selectedTransaction.transactionType
        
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
    
    @IBAction func infoButtonTapped(_ sender: Any) {
        tipView.show(forView: infoButton, withinSuperview: self.view)
    }
    
    @objc func checkAction(sender : UITapGestureRecognizer) {
        tipView.dismiss()
    }
}
