//
//  SendCoinRecipientVC.swift
//  Wallet
//
//  Created by kaushal panchal on 04/04/22.
//

import UIKit
import SwiftQRScanner
import AVFoundation

struct RecentSearchAddress: Codable {
    var address = ""
    var coinImageID = 0
    var coinName = ""
}
struct RecentNFTAddress: Codable {
    var address = ""
    var image = ""
    var Name = ""
}

class SendCoinRecipientVC: UIViewController {
    
    @IBOutlet weak var backgroundContentView    : UIView!
    @IBOutlet weak var searchContentView    : UIView!
    var isNFTTransaction:Bool!
    var selectedNFT = NFTItem()
    var createTransaction = CreateTransaction()
    var createTransactionRequestForNFT =  CreateNFTTransaction()
    var privatekey:String?
    @IBOutlet weak var searchBar   : UITextField! {
        didSet {
            searchBar.delegate =  self
            searchBar.setLeftPaddingPoints(10.0)
            searchBar.attributedPlaceholder = NSAttributedString(
                string: "Wallet Address", attributes: [NSAttributedString.Key.foregroundColor: UIColor(red: 22.0/255.0, green: 28.0/255.0, blue: 38.0/255.0, alpha: 0.2)]
            )
        }
    }

    @IBOutlet weak var recipientListTableview    : UITableView! {
        didSet {
            recipientListTableview.register(UINib(nibName: "RecipientsTableViewCell", bundle: nil), forCellReuseIdentifier: "RecipientsTableViewCell")
            recipientListTableview.register(UINib(nibName: "TransactionHeaderCell", bundle: nil), forCellReuseIdentifier: "TransactionHeaderCell")
            recipientListTableview.estimatedRowHeight = 75
        }
    }
    
   
    override func viewDidLoad() {
        super.viewDidLoad()
       
       // view.setTemplateWithSubviews(true, viewBackgroundColor: .systemBackground)
        privatekey = KeychainData.shared.getETHPrivateKey
        // Do any additional setup after loading the view.
        setupUI()
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.recipientListTableview.reloadData()
    }
    private func setupUI(){
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
    }
    override func viewDidLayoutSubviews() {
        DispatchQueue.main.async {
            self.backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
            self.addBorderGradient(to: self.searchContentView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
        }
    }

    @IBAction func backArrowButtonTapped(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func closeButtonTapped(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }

    func presentCameraSettings() {
        let alertController = UIAlertController(title: "Unable to access the Camera",
                                      message: "To enable access, go to Settings > Privacy > Camera and turn on Camera access for this app.",
                                      preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "Cancel", style: .default))
        alertController.addAction(UIAlertAction(title: "Settings", style: .cancel) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url, options: [:], completionHandler: { _ in
                    // Handle
                })
            }
        })

        present(alertController, animated: true)
    }
    @IBAction func qrCodeButtonTapped(_ sender: Any) {
        if AVCaptureDevice.authorizationStatus(for: .video) ==  .authorized {
            let scanner = QRCodeScannerController()
            scanner.delegate = self
            self.present(scanner, animated: true, completion: nil)
        } else {
            AVCaptureDevice.requestAccess(for: .video, completionHandler: { (granted: Bool) in
                if granted {
                    DispatchQueue.main.async {
                        let scanner = QRCodeScannerController()
                        scanner.delegate = self
                        self.present(scanner, animated: true, completion: nil)
                    }                    
                } else {
                    DispatchQueue.main.async {
                        self.presentCameraSettings()
                    }
                }
            })
        }
    }
    @IBAction func nextButtonTapped(_ sender: Any) {
        if searchBar.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).count > 0 {
           
         
            if isNFTTransaction == false {
                var savedAddresses = UserDefaultManager.shared.getRecipientsAddress()
                let sendCoinSummaryVC = SendCoinSummaryVC.instantiate(fromAppStoryboard: .WalletPortfolio)
                sendCoinSummaryVC.modalPresentationStyle = .overFullScreen
                self.createTransaction.to = searchBar.text?.stringByRemovingWhitespaces
             
                if savedAddresses.contains(where: { $0.address.lowercased() == self.createTransaction.to?.lowercased() }) {
                    if let indexOfObject = savedAddresses.firstIndex(where: {$0.address.lowercased() == self.createTransaction.to?.lowercased()}) {
                        savedAddresses[indexOfObject] = RecentSearchAddress(address: self.createTransaction.to ?? "", coinImageID: self.createTransaction.selectedCoin.imageId ?? 0, coinName: self.createTransaction.selectedCoin.token ?? "")
                    }
                } else {
                    savedAddresses.append(RecentSearchAddress(address: self.createTransaction.to ?? "", coinImageID: self.createTransaction.selectedCoin.imageId ?? 0, coinName: self.createTransaction.selectedCoin.token ?? ""))
                }
                sendCoinSummaryVC.createTransaction = self.createTransaction
                UserDefaultManager.shared.saveRecipientsAddress(savedAddresses)
                self.present(sendCoinSummaryVC, animated: true, completion: nil)
            }else
            {
                var savedAddresses = UserDefaultManager.shared.getRecipientsNFTAddress()
                let sendNFTSummaryVC = NFTTransactionSummaryVC.instantiate(fromAppStoryboard: .WalletPortfolio)
                sendNFTSummaryVC.modalPresentationStyle = .overFullScreen
                self.createTransactionRequestForNFT.to = searchBar.text?.stringByRemovingWhitespaces
                
                var strImageUrl = ""
                if let metadata = self.selectedNFT.metadata {
                    let dict = metadata.toJSON() as? [String:AnyObject]
                    if let imageUrl = dict?["image"] as? String {
                        strImageUrl = imageUrl
                    }
                   
                }
                if savedAddresses.contains(where: { $0.address.lowercased() == self.createTransactionRequestForNFT.to?.lowercased() }) {
                   
                   
                    if let indexOfObject = savedAddresses.firstIndex(where: {$0.address.lowercased() == self.createTransactionRequestForNFT.to?.lowercased()}) {
                        savedAddresses[indexOfObject] = RecentNFTAddress(address: self.createTransactionRequestForNFT.to ?? "", image: strImageUrl , Name: self.selectedNFT.name ?? "")
                    }
                } else {
                    
                    savedAddresses.append(RecentNFTAddress(address: self.createTransactionRequestForNFT.to ?? "", image: strImageUrl , Name: self.selectedNFT.name ?? ""))
                
                }
                UserDefaultManager.shared.saveRecipientsNFTAddress(savedAddresses)
                sendNFTSummaryVC.createTransaction = self.createTransactionRequestForNFT
                sendNFTSummaryVC.selectedNFT = selectedNFT
                self.present(sendNFTSummaryVC, animated: true, completion: nil)
            }
           
            
           
          
          
           
           
        } else {
            self.showAlertMessage(vc: self, titleStr: "", messageStr: "Please enter recipient address")
        }
        
    }
}


extension SendCoinRecipientVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isNFTTransaction == false {
            return UserDefaultManager.shared.getRecipientsAddress().count
        }else
        {
            return UserDefaultManager.shared.getRecipientsNFTAddress().count
           
        }
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: RecipientsTableViewCell.self), for: indexPath) as! RecipientsTableViewCell
        cell.selectionStyle = .none
        if isNFTTransaction == false {
            let selectedValue = UserDefaultManager.shared.getRecipientsAddress()[indexPath.row]
            cell.setupCellItem(model: selectedValue)
        }else
        {
            let selectedValue = UserDefaultManager.shared.getRecipientsNFTAddress()[indexPath.row]
            cell.setupNFTCellItem(model: selectedValue)
        }
      
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if isNFTTransaction == false {
            let selectedValue = UserDefaultManager.shared.getRecipientsAddress()[indexPath.row]
            searchBar.text = selectedValue.address
            createTransaction.to = selectedValue.address
        }else
        {
            let selectedValue = UserDefaultManager.shared.getRecipientsNFTAddress()[indexPath.row]
            searchBar.text = selectedValue.address
            createTransactionRequestForNFT.to = selectedValue.address
        }
       
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = Bundle.main.loadNibNamed("TransactionHeaderCell", owner: self, options: nil)?.first as? UIView
        return headerView
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return UserDefaultManager.shared.getRecipientsAddress().count > 0 ? 30 : 0
    }
}

extension SendCoinRecipientVC : UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        DispatchQueue.main.async {
            self.addBorderGradient(to: self.searchContentView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 1.0), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 1.0), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)

        }
        return true
        
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        DispatchQueue.main.async {
            self.addBorderGradient(to: self.searchContentView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
        }
        
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        DispatchQueue.main.async {
            self.addBorderGradient(to: self.searchContentView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
        }
        return true
    }
}



extension SendCoinRecipientVC: QRScannerCodeDelegate {
    func qrScannerDidFail(_ controller: UIViewController, error: QRCodeError) {
        print("error:\(error)")
    }
    
    func qrScanner(_ controller: UIViewController, scanDidComplete result: String) {
        let queryItems = URLComponents(string: result)?.queryItems
        let address = queryItems?.filter({$0.name == "address"}).first
        searchBar.text = address?.value
        createTransaction.to = address?.value
    }
    
    func qrScannerDidFail(_ controller: UIViewController, error: String) {
        print("error:\(error)")
    }
    
    func qrScannerDidCancel(_ controller: UIViewController) {
        print("SwiftQRScanner did cancel")
    }
}
