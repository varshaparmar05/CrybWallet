//
//  ReceiveCryptoVC.swift
//  Wallet
//
//  Created by kaushal panchal on 04/04/22.
//

import UIKit

class ReceiveCryptoVC: UIViewController {
    @IBOutlet weak var coinDetailView: UIView!
    @IBOutlet weak var viewBack: UIView!
    @IBOutlet weak var coinNameLabel: UILabel!
    @IBOutlet weak var coinImageview: UIImageView!
    @IBOutlet weak var coinSortNameLabel: UILabel!
    @IBOutlet weak var coinBalanceLabel: UILabel!
    @IBOutlet weak var reciverAddressLabel: UILabel!
    @IBOutlet weak var lblDeclaration: UILabel!
    @IBOutlet weak var networkName: UILabel!
    @IBOutlet weak var qrCodeImageview: UIImageView!
    @IBOutlet weak var shareAddressButton: UIButton!
    @IBOutlet weak var btnCopy: UIButton!

    var selectedCoin = TokenItem()
    let viewModel = ReceiveListingViewModel()
    var strWalletAddress = String()
    var strQty = "0"
    override func viewDidLoad() {
        super.viewDidLoad()
        btnCopy.isHidden = true
        // Do any additional setup after loading the view.
        setupUI()
    }
    

    func setupUI() {
        coinNameLabel.text = selectedCoin.name?.capitalized
        coinImageview.kf.setImage(with: URL(string: ApiManager.shared.getImageUrl(imageID: selectedCoin.imageId ?? 0)))
        coinSortNameLabel.text = selectedCoin.token
        coinBalanceLabel.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "") \(selectedCoin.balance ?? 0)"
        networkName.text = selectedCoin.network
        callApiForGettinWalletAddress()
        lblDeclaration.text = "Send only \(selectedCoin.tokenApiId!) (\(selectedCoin.token!)) to this address.\nSending any other coins may result in permanent loss"
    }
    override func viewDidLayoutSubviews() {
        DispatchQueue.main.async {
            self.addBorderGradient(to: self.coinDetailView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
            self.addBorderGradient(to: self.shareAddressButton, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
        }
    }
    
    private func callApiForGettinWalletAddress(){
        var requestParams = [String: Any]()
        requestParams["user_wallet_group_id"] = UserDefaultManager.shared.groupID
        requestParams["network"] = selectedCoin.network
        SwiftLoader.show(vc: self)
        viewModel.callGetUserWalletByNetworkApi(with: requestParams) { [self] response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    self.strWalletAddress = resultData.result?.wallet_address ?? ""
                    self.reciverAddressLabel.text = self.strWalletAddress
                    btnCopy.isHidden = false
                    if let image = self.generateQRCode(from: "https://link.wallet.com/send?asset=\(self.selectedCoin.tokenApiId ?? "")&value=\(Int(self.strQty) ?? 0 * 10^(self.selectedCoin.tokenDecimal ?? 0))&amount=\(self.strQty)&address=\(self.strWalletAddress)") {
                        self.qrCodeImageview.image = image
                    }
                }
                case .failure(let error):
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                    break

            }
        }
    }
    @IBAction func copyAddress(_ sender: Any) {
        UIPasteboard.general.string = self.strWalletAddress
        self.showToast(toastMessage: "Copied",0.4)
        
    }
    @IBAction func shareAddressTapped(_ sender: Any) {
        // text to share
        let text = "My Address: \(self.strWalletAddress)"
        let image = UIImage(view: viewBack)

      //  let image = qrCodeImageview.image

        // set up activity view controller
        let textToShare = [ text, image] as [Any]
        let activityViewController = UIActivityViewController(activityItems: textToShare, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
        
        // exclude some activity types from the list (optional)
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook]
        
        // present the view controller
        self.present(activityViewController, animated: true, completion: nil)
        
    }
    
    @IBAction func requestPaymentTapped(_ sender: Any) {
        let ac = UIAlertController(title: "Enter Amount", message: nil, preferredStyle: .alert)
        ac.addTextField(configurationHandler: { textField in
            textField.keyboardType = .numberPad
        })
        let submitAction = UIAlertAction(title: "Confirm", style: .default) { [unowned ac] _ in
            if let answer = ac.textFields?[0], answer.text?.trimmingCharacters(in: .whitespacesAndNewlines).count ?? 0 > 0 {
                self.strQty = answer.text ?? ""
                if let image = self.generateQRCode(from: "https://link.wallet.com/send?asset=\(self.selectedCoin.tokenApiId ?? "")&value=\(Int(self.strQty)! * 10^(self.selectedCoin.tokenDecimal ?? 0))&amount=\(self.strQty)&address=\(self.strWalletAddress)") {
                    self.qrCodeImageview.image = image
                }
            }
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) { _ in  }
        ac.addAction(cancelAction)
        ac.addAction(submitAction)
        
        present(ac, animated: true)
    }
    @IBAction func coinDetailTapped(_ sender: Any) {
        let receiveItemVc = ReceiveItemListingVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        receiveItemVc.modalPresentationStyle = .overFullScreen
        receiveItemVc.delegate = self
        receiveItemVc.bISFromReceivedCoin = true
        self.present(receiveItemVc, animated: true, completion: nil)
    }
    
}
extension ReceiveCryptoVC: PanModalPresentable {

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .darkContent
    }

    var panScrollable: UIScrollView? {
        return nil
    }

    var longFormHeight: PanModalHeight {
        return .contentHeight(380 + qrCodeImageview.bounds.size.height)
    }
    
    var shortFormHeight: PanModalHeight {
        return .contentHeight(380 + qrCodeImageview.bounds.size.height)
    }

    var anchorModalToLongForm: Bool {
        return true
    }
}

extension ReceiveCryptoVC : ReceiveItemListingVCProtocol {
    func updateSelectedItem(selectedItem: TokenItem) {
        selectedCoin = selectedItem
        setupUI()
    }
}
