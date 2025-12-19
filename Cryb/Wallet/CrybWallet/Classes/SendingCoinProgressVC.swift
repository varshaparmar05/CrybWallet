//
//  SendingCoinProgressVC.swift
//  Wallet
//
//  Created by kaushal panchal on 04/04/22.
//

import UIKit
import SafariServices

class SendingCoinProgressVC: UIViewController,SFSafariViewControllerDelegate {
    
    @IBOutlet weak var backgroundContentView    : UIView!
    @IBOutlet weak var recipentsAddressLabel: UILabel!
    @IBOutlet weak var takeMomentTextLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var sendingStatusImageview: UIImageView!
    @IBOutlet weak var viewTransactionButton: UIButton!
    @IBOutlet weak var closeButton: UIButton!
    
    var isNFTSent:Bool!
    var signedTxn = String()
    var network = String()
    var tokenid = String()
    var address = String()
    var receipantAddress = String()
    let viewModel = SendListingViewModel()
    var txnHash = String()
    var transactionId = String()
    
   
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        setupUI()
    }
    
    private func setupUI(){
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        viewTransactionButton.isHidden = true
        recipentsAddressLabel.text = receipantAddress.tokenAddressFormate()
        if isNFTSent == false {
            callApiForSentTransaction()
        }else
        {
            callApiForSentNFTTransaction()
        }
     
        DispatchQueue.main.asyncAfter(deadline: .now() + 60.0) { [self] in
            if   statusLabel.text != "Sent!" {
                self.closeButton.isHidden = false
                
                let alert = UIAlertController(title: "In processing", message: "We will notify the updates", preferredStyle: .alert);
                alert.addAction(UIAlertAction(title: "OK", style: .destructive, handler: { _ in
                    view.window?.rootViewController?.dismiss(animated: true, completion: nil)
                }))
                self.present(alert, animated: true, completion: nil)
            }
            
            
        }
    }
    
    func updateSentUI() {
        sendingStatusImageview.image = UIImage(named: "ic_sent")
        statusLabel.text = "Sent!"
        recipentsAddressLabel.text = receipantAddress.tokenAddressFormate()
        if network == "SOL-20" {
            viewTransactionButton.isHidden = true
        }else
        {
            viewTransactionButton.isHidden = false
        }
       
        closeButton.isHidden = false
    }
    @IBAction func clickClose(_ sender: Any) {
        view.window?.rootViewController?.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func viewTransactionTapped(_ sender: Any) {
        let trasactionsDetailsVC = TrasactionsDetailsVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        trasactionsDetailsVC.txnHash = self.txnHash
        trasactionsDetailsVC.transactionId = self.transactionId
        trasactionsDetailsVC.modalPresentationStyle = .overFullScreen
        self.present(trasactionsDetailsVC, animated: true, completion: nil)
    }
    
    private func callApiForSentTransaction(){
        var requestParams = [String: Any]()
        
        requestParams["wallet_group_id"] = UserDefaultManager.shared.groupID
        requestParams["signedTxn"] = signedTxn
        requestParams["network"] = network
        requestParams["token_contract_address"] = address
        SwiftLoader.show(vc: self)
        viewModel.callSendTransactionApi(with: requestParams) { response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    self.takeMomentTextLabel.text = "\(resultData.message ?? "")"
                    self.updateSentUI()
                    self.txnHash = resultData.result?.txnHash ?? ""
                    self.transactionId = resultData.result?.transactionId ?? ""
                } else {
                    let alert = UIAlertController(title: "Error", message: resultData.message, preferredStyle: .alert);
                    alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
                        self.dismiss(animated: true, completion: nil)
                    }))
                    self.present(alert, animated: true, completion: nil)
                }
            case .failure(_): break
                
            }
        }
    }
    private func callApiForSentNFTTransaction(){
        var requestParams = [String: Any]()
        /*
         {
         "signedTxn":"0xf86b80849504318783013880945ed62c7ea3e9ebb5b580bb57b714f6ba96d3d0d587354a6ba7a180008077a085cd9734312d3ba5b8a37289823884e00e487144439ed9a7ed5e45907b5f96fca05b3be8e761b840ec4504abfb41cd0965a94d58869431648c9d452332ef5f1e04",
         "wallet_group_id":"74a88107-3f64-4492-817b-4fa94b306a1f",
         "coin_address":"0xf2bef14716336c87f90030a4be1e92c0ec37fd9f",
         "token_id":"146"
         */
        requestParams["wallet_group_id"] = UserDefaultManager.shared.groupID
        requestParams["signedTxn"] = signedTxn
        requestParams["token_id"] = tokenid
        requestParams["coin_address"] = address
        SwiftLoader.show(vc: self)
        viewModel.callSendNFTTransactionApi(with: requestParams) { response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    self.takeMomentTextLabel.text = "\(resultData.message ?? "")"
                    self.updateSentUI()
                    self.txnHash = resultData.result?.txnHash ?? ""
                    self.transactionId = resultData.result?.transactionId ?? ""
                } else {
                    let alert = UIAlertController(title: "Error", message: resultData.message, preferredStyle: .alert);
                    alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
                        self.dismiss(animated: true, completion: nil)
                    }))
                    self.present(alert, animated: true, completion: nil)
                }
            case .failure(_): break
                
            }
        }
    }
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true, completion: nil)
    }
}
