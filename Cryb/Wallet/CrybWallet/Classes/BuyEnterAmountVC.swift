//
//  BuyEnterAmountVC.swift
//  Wallet
//
//  Created by Varsha Parmar on 13/04/22.
//

import UIKit

class BuyEnterAmountVC: UIViewController, BuyProviderListVCVCProtocol {
    func updateSelectedItem(selectedItem: ProviderItem) {
        self.providerItem = selectedItem
        updateUI()
    }
    
    
    @IBOutlet weak var backgroundContentView    : UIView!
    @IBOutlet weak var CoinAmountTextfield: UITextField!
    @IBOutlet weak var currencyTypeLabel: UILabel!
    @IBOutlet weak var coinChangedvalueLabel: UILabel!
    @IBOutlet weak var coinTypeChangedLabel: UILabel!
    @IBOutlet weak var coinTypeLabel: UILabel!
    
    @IBOutlet weak var coinDetailView: UIView!
    
    
    var item = TokenItem()
    let receiveListingViewModel = ReceiveListingViewModel()
    var createTransactionRequest =  CreateTransaction()
    
    @IBOutlet weak var btnNext: UIButton!
    @IBOutlet weak var lblCoinType: UILabel!
    
    
    @IBOutlet weak var imgProvider: UIImageView!
    @IBOutlet weak var lblProviderName: UILabel!
    @IBOutlet weak var lblProviderDescription: UILabel!
    var amountmanage : (String?,String?)?
    //    var item:TokenItem!
    var providerItem:ProviderItem!
    var selectedCoinType = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""
    //  var allRates : [Rates]?
    var dictRates : [String :Any]?
    let exchangviewModel = CoinExchangeViewModel()
    
    let transakSupportedCoins = ["binancecoin","ethereum","usd-coin","tether","matic-network","solana"]
    override func viewDidLoad() {
        super.viewDidLoad()
        //For row
        if let def = UserDefaults.standard.object(forKey: "AllExchangeRate") as? Data
        {
            self.dictRates = try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(def) as? [String :Any]
        } else {
            exchangviewModel.CallExchange()
        }
        setupUI()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    
    private func setupUI(){
        
        
        
        currencyTypeLabel.text = "Buy \(item.token ?? (UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""))"
        
        
        btnNext.alpha = 0.7
        btnNext.isEnabled = false
        
        
        lblCoinType.text = item.token
        coinTypeChangedLabel.text = item.token
        coinChangedvalueLabel.text = "0"
        coinTypeLabel.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "")"
        
        
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        callApiForGettinWalletAddress()
        //    callExchangeRateAPI()
    }
    func updateUI()
    {
        lblProviderName.text = providerItem.Name
        lblProviderDescription.text = providerItem.Detail
    }
    
    
    override func viewDidLayoutSubviews() {
        DispatchQueue.main.async {
            self.addBorderGradient(to: self.coinDetailView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
        }
        
    }
    
    //MARK:- API Call--------------------------------------
    private func callApiForGettinWalletAddress(){
        var requestParams = [String: Any]()        
        requestParams["user_wallet_group_id"] = UserDefaultManager.shared.groupID
        requestParams["network"] = item.network
        SwiftLoader.show(vc: self)
        receiveListingViewModel.callGetUserWalletByNetworkApi(with: requestParams) { response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    self.createTransactionRequest.network = self.item.network
                    self.createTransactionRequest.coin_address = self.item.address
                    self.createTransactionRequest.from = resultData.result?.wallet_address ?? ""
                    self.createTransactionRequest.selectedCoin = self.item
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
    
    @IBAction func clickSwapCoinType(_ sender: Any) {
        
        if selectedCoinType == UserDefaultManager.shared.defaultCurrency?.currencyName ?? "" {
            lblCoinType.text = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""  //Right SWipe label
            
            selectedCoinType = item.token!
            //Cointype Prefix
            coinTypeLabel.text = ""
            coinTypeLabel.isHidden = true
            // Below Cointype Changes
            coinTypeChangedLabel.text = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""
            coinChangedvalueLabel.text = amountmanage?.0
            CoinAmountTextfield.text = amountmanage?.1
        }else{
            lblCoinType.text = item.token
            
            selectedCoinType = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""
            //Cointype Prefix
            coinTypeLabel.text = UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? ""
            coinTypeLabel.isHidden = false
            
            // Below Cointype Changes
            coinTypeChangedLabel.text = item.token
            coinChangedvalueLabel.text = amountmanage?.0
            CoinAmountTextfield.text = amountmanage?.1
            
        }
        amountmanage = (CoinAmountTextfield.text, coinChangedvalueLabel.text)
    }
    
    @IBAction func coinDetailTapped(_ sender: Any) {
        let sentItemVc = BuyProviderListVC.instantiate(fromAppStoryboard: .Wallet)
        sentItemVc.modalPresentationStyle = .overFullScreen
        sentItemVc.delegate = self
        sentItemVc.bISFromProviderCoin = true
        self.present(sentItemVc, animated: true, completion: nil)
    }
    
    @IBAction func nextButtonTapped(_ sender: Any) {
        
        
        if(CoinAmountTextfield.text!.count > 0 &&  Float(CoinAmountTextfield.text!) == 0)
        {
            self.showAlertMessage(vc:self , titleStr: appName, messageStr: "Please enter amount")
            return
        }
        let transakVC = TransakProviderVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        if selectedCoinType == UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""{
            transakVC.amountInDoller = Float(CoinAmountTextfield.text ?? "") ?? 0.0
            //            self.createTransactionRequest.amount =   Float(coinChangedvalueLabel.text!)
            
        } else {
            transakVC.amountInDoller = Float(coinChangedvalueLabel.text ?? "") ?? 0.0
            //            self.createTransactionRequest.amount = Float(CoinAmountTextfield.text!)
        }
        
        if transakSupportedCoins.contains(item.tokenApiId ?? ""){
            transakVC.network = item.network ?? ""
            transakVC.tokenAddress = self.createTransactionRequest.from ?? ""
            transakVC.tokenId = item.token ?? ""
            transakVC.delegate = self
            let nav = UINavigationController(rootViewController: transakVC)
            self.present(nav, animated: true)
        }else{
            self.showAlertMessage(vc: self, titleStr: appName, messageStr: "Transak not supported \(item.tokenApiId!)")
        }
        
        
    }
}

extension BuyEnterAmountVC :UITextFieldDelegate{
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool
    {
        let text = NSString(string: textField.text!).replacingCharacters(in: range, with: string)
        let enterAmount = Double(text)
        if !text.isEmpty && enterAmount != 0 {
            btnNext.alpha = 1
            btnNext.isEnabled = true
        }else{
            btnNext.alpha = 0.7
            btnNext.isEnabled = false
        }
        
        if let dictrates = dictRates, let keyDictObj =  dictrates[item.tokenApiId!], enterAmount != nil{
            let keyDict = keyDictObj as! [String :Any]
            if let amount = keyDict[UserDefaultManager.shared.defaultCurrency?.currencyKey ?? ""] {
                let bb = amount as! Double
                if selectedCoinType == UserDefaultManager.shared.defaultCurrency?.currencyName ?? "" {
                    let amntIndouble = bb
                    let calculated = enterAmount! / amntIndouble
                    
                    coinChangedvalueLabel.text = String(format: "%.4f", calculated)
                } else {
                    let amntIndouble = bb
                    let calculated = amntIndouble * enterAmount!
                    coinChangedvalueLabel.text = String(format: "%.4f", calculated)
                }
            }
        } else {
            CoinAmountTextfield.text = ""
            coinChangedvalueLabel.text = "0"
        }
        amountmanage = ("\(enterAmount ?? 0.0)", coinChangedvalueLabel.text)
        guard let oldText = textField.text, let r = Range(range, in: oldText) else {
            return true
        }
        
        let newText = oldText.replacingCharacters(in: r, with: string)
        let isNumeric = newText.isEmpty || (Double(newText) != nil)
        let numberOfDots = newText.components(separatedBy: ".").count - 1
        
        let numberOfDecimalDigits: Int
        if let dotIndex = newText.firstIndex(of: ".") {
            numberOfDecimalDigits = newText.distance(from: dotIndex, to: newText.endIndex) - 1
        } else {
            numberOfDecimalDigits = 0
        }
        
        return isNumeric && numberOfDots <= 1 && numberOfDecimalDigits <= 4
    }
    
}
extension BuyEnterAmountVC : TransakProviderVCProtocol{
    func transactionSuccess(status: Bool) {
        let buySuccessTransactionVC = BuySuccessTransactionVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        buySuccessTransactionVC.modalPresentationStyle = .overFullScreen
        buySuccessTransactionVC.issuccess = status
        self.present(buySuccessTransactionVC, animated: true, completion: nil)
    }
}

