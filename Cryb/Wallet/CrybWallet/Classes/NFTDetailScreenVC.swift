//
//  NFTDetailScreenVC.swift
//  CrybWallet
//
//  Created by kaushal panchal on 13/05/22.
//

import UIKit
import SafariServices
import UIKit
import SafariServices
import WebKit


struct CreateNFTTransaction : Codable {
    var from : String?
    var to : String?
    var Tokenid : String?
    var coin_address : String?
    var selectedNFT = NFTItem()
    var dictionary: [String: Any] {
        return ["from": from ?? "", "to": to ?? "","token_id": Tokenid ?? "", "coin_address":coin_address ?? "" ]
    }
}

class NFTDetailScreenVC: UIViewController,SFSafariViewControllerDelegate,WKNavigationDelegate,UIGestureRecognizerDelegate {
    
    //MARK: Outlet declaration--------------------------------------------------
    @IBOutlet weak var NFTDescriptionLabel: UILabel!
    @IBOutlet weak var NFTImageview: WKWebView!
    @IBOutlet weak var NFTNameLabel: UILabel!
    @IBOutlet weak var NFTSymbolLabel: UILabel!
    @IBOutlet weak var NFTTokenStandardLabel: UILabel!
    @IBOutlet weak var NFTTokenIDLabel: UILabel!
    @IBOutlet weak var contractAddressLabel: UILabel!
    @IBOutlet weak var creatorAddressLabel: UILabel!
    @IBOutlet weak var moreDetailButton: UIButton!
    @IBOutlet weak var const_NFTImageviewHeight: NSLayoutConstraint!
    //MARK: Declaration-
    var createTransactionRequestForNFT =  CreateNFTTransaction()
    var strExplorerUrl = String()
    var selectedNFT = NFTItem()
    let receiveListingViewModel = ReceiveListingViewModel()
    //MARK: Life cycle----------------------------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
        NFTImageview.layer.cornerRadius = 20
        NFTImageview.clipsToBounds = true
        
        // Do any additional setup after loading the view.
        setupUI()
    }
    //MARK: private methods-----------------------------------------------------
    private func setupUI(){
        NFTImageview.scrollView.bounces = false
        NFTImageview.scrollView.isScrollEnabled = false
        if let metadata = selectedNFT.metadata {
            let dict = metadata.toJSON() as? [String:AnyObject]
            if let imageUrl = dict?["image"] as? String {
                self.NFTImageview.navigationDelegate = self
                self.NFTImageview.load(URLRequest(url: URL(string: imageUrl)!))
            }
            if let description = dict?["description"] as? String {
                self.NFTDescriptionLabel.text = description
            }
        }
        
        NFTNameLabel.text = selectedNFT.name
        NFTSymbolLabel.text = "\(selectedNFT.symbol ?? "") \(selectedNFT.contractType ?? "")"
        NFTTokenStandardLabel.text = selectedNFT.contractType
        NFTTokenIDLabel.text = selectedNFT.tokenId
        contractAddressLabel.text = selectedNFT.tokenAddress?.tokenAddressFormate()
        creatorAddressLabel.text = selectedNFT.ownerOf?.tokenAddressFormate()
        if let tokenHash = selectedNFT.tokenHash, tokenHash.count > 0 {
            moreDetailButton.isHidden = false
        }else {
            moreDetailButton.isHidden = true
        }
        let gesture = UITapGestureRecognizer(target: self, action:  #selector(self.openImageInSeperateView))
        gesture.delegate = self
        self.NFTImageview.isUserInteractionEnabled = true
        self.NFTImageview.addGestureRecognizer(gesture)
        self.callApiForGettinWalletAddress()
    }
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
    //MARK: API Calling---------------------------------------------------------
    private func callApiForGettinWalletAddress(){
        var requestParams = [String: Any]()
        requestParams["user_wallet_group_id"] = UserDefaultManager.shared.groupID
        requestParams["network"] = "ERC-20"
        SwiftLoader.show(vc: self)
        receiveListingViewModel.callGetUserWalletByNetworkApi(with: requestParams) { response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    self.createTransactionRequestForNFT.coin_address = self.selectedNFT.tokenAddress
                    self.createTransactionRequestForNFT.Tokenid = self.selectedNFT.tokenId
                    self.createTransactionRequestForNFT.from = resultData.result?.wallet_address ?? ""
                    self.createTransactionRequestForNFT.selectedNFT = self.selectedNFT
                    
                   
                }
                case .failure(let error):
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                    break
                
            }
        }
    }
        //MARK: Action methods--------------------------------------------------
    @IBAction func sendButtonTapped(_ sender: Any)
    {
        let recipantVC = SendCoinRecipientVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        recipantVC.modalPresentationStyle = .overFullScreen
        recipantVC.isNFTTransaction = true
        recipantVC.selectedNFT = selectedNFT
        recipantVC.createTransactionRequestForNFT = self.createTransactionRequestForNFT
        self.present(recipantVC, animated: true, completion: nil)
    }
    @IBAction func favoriteButtonTapped(_ sender: Any) {
    }
    @IBAction func moreforHistoryTapped(_ sender: Any) {
       
        
        
//        let transactionListVC = TransactionListVC.instantiate(fromAppStoryboard: .WalletPortfolio)
//        transactionListVC.modalPresentationStyle = .overFullScreen
//        transactionListVC.selectedNFT = selectedNFT
//        transactionListVC.isNFTHistory = true
//        self.present(transactionListVC, animated: true, completion: nil)
    }
    @IBAction func moreDetailButtonTapped(_ sender: Any) {
        if strExplorerUrl.count > 0 {
            guard let url = URL(string: strExplorerUrl) else { return }
            let controller = SFSafariViewController(url: url)
            controller.delegate = self
            self.present(controller, animated: true, completion: nil)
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
    
extension NFTDetailScreenVC: PanModalPresentable {
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .darkContent
    }
    
    var panScrollable: UIScrollView? {
        return nil
    }
    
    var longFormHeight: PanModalHeight {
        return .contentHeight(UIScreen.main.bounds.size.height - 100)
    }
    
    var shortFormHeight: PanModalHeight {
        return .contentHeight(UIScreen.main.bounds.size.height - 100)
    }
    
    var anchorModalToLongForm: Bool {
        return true
    }
}
