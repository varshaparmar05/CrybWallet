//
//  NFTTransactionDetailVC.swift
//  Cryb
//
//  Created by Varsha Parmar on 30/06/22.
//

import UIKit
import SafariServices
import UIView_Shimmer
import WebKit

class NFTTransactionDetailVC: UIViewController,SFSafariViewControllerDelegate,WKNavigationDelegate,UIGestureRecognizerDelegate{
    //MARK: Outlet Declaration--------------------------------------------------
    @IBOutlet weak var lblConfirmation: UILabel!
    @IBOutlet weak var NFTImageview: WKWebView!
    @IBOutlet weak var lblUSDAmount: UILabel!
    @IBOutlet weak var lblTransactionStatus: UILabel!
    @IBOutlet weak var lblTransactionId: UILabel!
    @IBOutlet weak var lblFromAddress: UILabel!
    @IBOutlet weak var lblToAddress: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var lblNance: UILabel!
    @IBOutlet weak var lblCoinNetworkFee: UILabel!
    @IBOutlet weak var lblUSDNetworkFee: UILabel!
    @IBOutlet weak var moreDetailButton: UIButton!
    @IBOutlet weak var lblNetworkName: UILabel!
    @IBOutlet weak var backgroundContentView    : UIView!
    @IBOutlet weak var const_NFTImageviewHeight: NSLayoutConstraint!
    //MARK: Declaration--------------------------------------------------------
    var txnHash = String()
    var dictRates : [String :Any]?
    let viewModel = TransactionListingViewModel()
    var selectedTransaction : Txn!
    var transactionId = String()
    //MARK: Lify Cycle----------------------------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
        moreDetailButton.isEnabled = false
        moreDetailButton.alpha = 0.6
        self.NFTImageview.layer.cornerRadius = 20
        self.NFTImageview.clipsToBounds = true
        // Do any additional setup after loading the view.
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        view.setTemplateWithSubviews(true, viewBackgroundColor: .systemBackground)
        self.callTransactionDetailAPI()
    }
    //MARK: Private API call----------------------------------------------------
    //Setup call
    func setupInital(){
        NFTImageview.scrollView.bounces = false
        NFTImageview.scrollView.isScrollEnabled = false
        if let metadata = selectedTransaction.datas?.metadata {
            let dict = metadata.toJSON() as? [String:AnyObject]
            if let imageUrl = dict?["image"] as? String {
                self.NFTImageview.navigationDelegate = self
                self.NFTImageview.load(URLRequest(url: URL(string: imageUrl)!))
            }
            
        }
        
        let gestureimg = UITapGestureRecognizer(target: self, action:  #selector(self.openImageInSeperateView))
        gestureimg.delegate = self
        self.NFTImageview.isUserInteractionEnabled = true
        self.NFTImageview.addGestureRecognizer(gestureimg)
        lblDate.text =  selectedTransaction.createdAt?.changeFormat()
        lblNance.text = "\(selectedTransaction.txnReceipt?.nonce?.description ?? "-")"
        lblNetworkName.text = selectedTransaction.transactionNetwork
        let coinname = selectedTransaction.tokenApiId ?? ""
        let coinSymbol = selectedTransaction.coinSymbol ?? ""
        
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
                
            }
        }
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
        
        view.setTemplateWithSubviews(false)
    }
    @objc func openImageInSeperateView() {
        if let metadata = selectedTransaction.datas?.metadata {
            let dict = metadata.toJSON() as? [String:AnyObject]
            if let imageUrl = dict?["image"] as? String {
                guard let url = URL(string: imageUrl) else { return }
                let controller = SFSafariViewController(url: url)
                controller.delegate = self
                self.present(controller, animated: true, completion: nil)
            }
        }}
    //MARK: Private API call----------------------------------------------------
    func callTransactionDetailAPI() {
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
    //MARK: Action methods----------------------------------------------------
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
    //MARK: Safari Delegates----------------------------------------------------
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true, completion: nil)
    }
    //MARK: Webkit Delegates----------------------------------------------------
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.NFTImageview.evaluateJavaScript("document.readyState", completionHandler: { (complete, error) in
            if complete != nil {
                self.NFTImageview.evaluateJavaScript("document.body.offsetHeight", completionHandler: { (height, error) in
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        self.const_NFTImageviewHeight.constant = webView.scrollView.contentSize.height
                    }
                })
            }
        })
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}
