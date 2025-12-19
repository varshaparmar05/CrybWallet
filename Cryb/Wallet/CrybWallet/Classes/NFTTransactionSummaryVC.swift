//
//  NFTTransactionSummaryVC.swift
//  Cryb
//
//  Created by Varsha Parmar on 29/06/22.
//

import UIKit
import UIView_Shimmer
import WalletCore
import EasyTipView
import SwiftUI
import HDWalletKit
import SafariServices
import WebKit
class NFTTransactionSummaryVC: UIViewController ,SFSafariViewControllerDelegate,WKNavigationDelegate,UIGestureRecognizerDelegate{
    //MARK: Declaration------------------------------
    var createTransaction = CreateNFTTransaction()
    let viewModel = SendListingViewModel()
    var privatekey:String?
    var preferences = EasyTipView.Preferences()
    var gasfeetoken:Int64 = 1
    var tipView = EasyTipView(text: "")
    var createTransactionRequestForNFT =  CreateNFTTransaction()
    var strExplorerUrl = String()
  
    var selectedNFT = NFTItem()
    //MARK: Outlet Declaration-----------------------------------------------
    @IBOutlet weak var backgroundContentView    : UIView!
    @IBOutlet weak var NFTImageview: WKWebView!
    @IBOutlet weak var lblTotalPayable: UILabel!
    @IBOutlet weak var const_NFTImageviewHeight: NSLayoutConstraint!
    @IBOutlet weak var lblNetworkFee: UILabel!
    @IBOutlet weak var lblTo: UILabel!
    @IBOutlet weak var lblFrom: UILabel!
    @IBOutlet weak var infoButton: UIButton!
    //MARK: Life cycle------------------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
        view.setTemplateWithSubviews(true, viewBackgroundColor: .systemBackground)
        self.NFTImageview.layer.cornerRadius = 20
        self.NFTImageview.clipsToBounds = true
        privatekey = KeychainData.shared.getETHPrivateKey
        setupUI()
        // Do any additional setup after loading the view.
    }
    //MARK: Action methods--------------------------------------------
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func backArrowButtonTapped(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func sendButtonTapped(_ sender: Any)
    {
        self.callApiForCreateTransaction()
    }
    @IBAction func infoButtonTapped(_ sender: Any) {
        tipView.show(forView: infoButton, withinSuperview: self.view)
    }
    //MARK: Private Methods
    @objc func openImageInSeperateView() {
        if let metadata = selectedNFT.metadata {
            let dict = metadata.toJSON() as? [String:AnyObject]
            if let imageUrl = dict?["image"] as? String {
                guard let url = URL(string: imageUrl) else { return }
                let controller = SFSafariViewController(url: url)
                controller.delegate = self
                self.present(controller, animated: true, completion: nil)
            }
        }}
    private func setupUI(){
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        lblFrom.text = createTransaction.from?.tokenAddressFormate()
        lblTo.text = createTransaction.to?.tokenAddressFormate()
        
        preferences.drawing.font = UIFont(name: "Karla-Regular", size: 13)!
        preferences.drawing.foregroundColor = .white
        preferences.drawing.backgroundColor =  UIColor(red: 86.0/255.0, green: 117.0/255.0, blue: 235.0/255.0, alpha: 1.0)
        preferences.drawing.arrowPosition = EasyTipView.ArrowPosition.top
        preferences.drawing.textAlignment = .left
        preferences.animating.dismissOnTap = true
        tipView = EasyTipView(text: "The maximum gas fee that may be used to complete this transaction", preferences: preferences)
        let gesture = UITapGestureRecognizer(target: self, action:  #selector(self.checkAction))
        self.view.addGestureRecognizer(gesture)
        callEstimateGasFees()
      //For image
        NFTImageview.scrollView.bounces = false
        NFTImageview.scrollView.isScrollEnabled = false
        if let metadata = selectedNFT.metadata {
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
        
        
      
    }
    @objc func checkAction(sender : UITapGestureRecognizer) {
        tipView.dismiss()
    }
    //MARK: API Calling ------------------------
    func callEstimateGasFees(){
       SwiftLoader.show(vc: self)
       var requestParams = [String: Any]()
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["network"] = "ERC-20"
        viewModel.callEstimateGasFeesApi(with: requestParams) { [self] response in
               self.view.setTemplateWithSubviews(false)
           SwiftLoader.hide()
           switch response {
           case .success(let resultData):
               if resultData.success == true {
                   if let gasfees = Float(resultData.result?.maxGasFee ?? "")  {
                        self.lblNetworkFee.text = "ETH\(gasfees)"

                       self.lblTotalPayable.text = "ETH\(gasfees)"
                   }
               }
               case .failure(let error):
                       self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                   break

           }
       }
   }
   
    func callApiForCreateTransaction(){
       SwiftLoader.show(vc: self)

       viewModel.callCreateNFTTransactionObjectApi(with: createTransaction.dictionary) { response in
           SwiftLoader.hide()
           switch response {
           case .success(let resultData):
               if resultData.success == true {
                   if let transactionBuild = resultData.result?.txnBuild, let chainID = resultData.result?.chainId{
                       print(transactionBuild)
                       //Step 1: - Generate Address
                       let signer = EIP155Signer(chainId: Int(chainID) ?? 0)
                       let value = Int(transactionBuild.value?.dropFirst(2) ?? "", radix: 16)
                       let gasPrice = Int(transactionBuild.gasPrice?.dropFirst(2) ?? "", radix: 16) ?? 0
                       let gasLimit = Int(transactionBuild.gasLimit?.dropFirst(2) ?? "", radix: 16) ?? 0
                       let nonce = Int(transactionBuild.nonce?.dropFirst(2) ?? "", radix: 16) ?? 0

                       let rawTransaction1 = EthereumRawTransaction(
                           value: Wei(value ?? 0),
                           to: transactionBuild.to ?? "",
                           gasPrice: gasPrice,
                           gasLimit:  gasLimit,
                           nonce:  nonce,
                           data: Data(hex: String(transactionBuild.data?.dropFirst(2) ?? ""))
                       )

                       guard let signed = try? signer.sign(rawTransaction1, privateKey: PrivateKey(pk: self.privatekey!, coin: .ethereum)!) else { return }

                       let sendingCoinProgressVC = SendingCoinProgressVC.instantiate(fromAppStoryboard: .WalletPortfolio)
                       sendingCoinProgressVC.modalPresentationStyle = .overFullScreen
                       sendingCoinProgressVC.isNFTSent = true
                       sendingCoinProgressVC.network = "ERC-20"
                       sendingCoinProgressVC.tokenid = self.createTransaction.selectedNFT.tokenId ?? ""
                       sendingCoinProgressVC.address = self.createTransaction.selectedNFT.tokenAddress ?? ""
                       sendingCoinProgressVC.signedTxn = signed.dataToHexString().addHexPrefix()
                       sendingCoinProgressVC.receipantAddress = self.createTransaction.to ?? ""
                       self.present(sendingCoinProgressVC, animated: true, completion: nil)
                   }
               } else {
                   self.showAlertMessage(vc: self, titleStr: "Error", messageStr: resultData.message ?? "")
               }
               case .failure(let error):
                       self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                   break

           }
       }
   }
   
    //MARK: Webview Delegates---------------------------------------------------
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true, completion: nil)
    }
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
