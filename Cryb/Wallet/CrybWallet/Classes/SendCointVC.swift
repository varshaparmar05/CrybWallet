//
//  SendCointVC.swift
//  Wallet
//
//  Created by kaushal panchal on 01/04/22.
//

import UIKit
struct CreateTransaction : Codable {
    var from : String?
    var to : String?
    var network : String?
    var coin_address : String?
    var amount : Float?
    var selectedCoin = TokenItem()
    var amountInCurrency : Float?
    var dictionary: [String: Any] {
        return ["from": from ?? "", "to": to ?? "","network": network ?? "", "coin_address":coin_address ?? "" , "amount": "\(amount?.roundToDecimal(4) ?? 0.0)" ]
    }
}

class SendCointVC: UIViewController {
    
    @IBOutlet weak var backgroundContentView    : UIView!
    @IBOutlet weak var CoinAmountTextfield: UITextField!
    @IBOutlet weak var currencyTypeLabel: UILabel!
    @IBOutlet weak var coinChangedvalueLabel: UILabel!
    @IBOutlet weak var coinTypeChangedLabel: UILabel!
    @IBOutlet weak var coinTypeLabel: UILabel!
    
    @IBOutlet weak var coinDetailView: UIView!
    
    @IBOutlet weak var coinNameLabel: UILabel!
    @IBOutlet weak var coinImageview: UIImageView!
    @IBOutlet weak var coinSortNameLabel: UILabel!
    @IBOutlet weak var coinBalanceLabel: UILabel!
    @IBOutlet weak var coinNetworkLabel: UILabel!
    
    var selectedCoin = TokenItem()
    let receiveListingViewModel = ReceiveListingViewModel()
    let sendListingViewModel = SendListingViewModel()
    
    var createTransactionRequest =  CreateTransaction()
    
    @IBOutlet weak var btnNext: UIButton!
    @IBOutlet weak var lblCoinType: UILabel!
    
    
    var amountmanage : (String?,String?)?
    var selectedCoinType = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""
    var dictRates : [String :Any]?
    let exchangviewModel = CoinExchangeViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //For row
        
        
        if let def = UserDefaults.standard.object(forKey: "AllExchangeRate") as? Data
        {
            self.dictRates = try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(def) as? [String :Any]
        }else
        {
            exchangviewModel.CallExchange()
        }
        setupUI()
    }
    
    
    private func setupUI(){
        coinSortNameLabel.text = selectedCoin.token
        coinBalanceLabel.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "") \(selectedCoin.tokenbalance ?? 0)"
        coinNameLabel.text = selectedCoin.name?.capitalized
        coinImageview.kf.setImage(with: URL(string: ApiManager.shared.getImageUrl(imageID: selectedCoin.imageId ?? 0)))
        coinNetworkLabel.text = selectedCoin.network
        //For exchange value
        CoinAmountTextfield.text = ""
        lblCoinType.text = selectedCoin.token
        coinTypeChangedLabel.text = selectedCoin.token
        coinChangedvalueLabel.text = "0"
        coinTypeLabel.text = UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? ""
        btnNext.alpha = 0.7
        btnNext.isEnabled = false
        currencyTypeLabel.text = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""
        gradient.frame = self.view.bounds
        
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        coinNameLabel.text = selectedCoin.tokenApiId?.capitalized
        coinImageview.kf.setImage(with: URL(string: ApiManager.shared.getImageUrl(imageID: selectedCoin.imageId ?? 0)))
        coinSortNameLabel.text = selectedCoin.token
        coinBalanceLabel.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "") \(selectedCoin.balance ?? 0)"
        callApiForGettinWalletAddress()
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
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
        requestParams["network"] = selectedCoin.network
        SwiftLoader.show(vc: self)
        receiveListingViewModel.callGetUserWalletByNetworkApi(with: requestParams) { response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    self.createTransactionRequest.network = self.selectedCoin.network
                    self.createTransactionRequest.coin_address = self.selectedCoin.address
                    self.createTransactionRequest.from = resultData.result?.wallet_address ?? ""
                    self.createTransactionRequest.selectedCoin = self.selectedCoin
                    self.callEstimateGasFees()
                }
                case .failure(let error):
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                    break
                
            }
        }
    }
    private func callEstimateGasFees(){
        SwiftLoader.show(vc: self)
        var requestParams = [String: Any]()
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["network"] = selectedCoin.network
        sendListingViewModel.callEstimateGasFeesApi(with: requestParams) { response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let gasfees = Float(resultData.result?.maxGasFee ?? ""), let gasFeeInToken = Float(resultData.result?.maxGasFeeInToken ?? ""), let coinBalance = self.selectedCoin.balance, let tokenBalance = self.selectedCoin.tokenbalance   {
                        self.selectedCoin.balance =  (coinBalance - gasfees)
                        self.selectedCoin.tokenbalance =  (tokenBalance - gasFeeInToken)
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
    @IBAction func clickSwapCoinType(_ sender: Any) {
        
        if selectedCoinType == UserDefaultManager.shared.defaultCurrency?.currencyName ?? "" {
            lblCoinType.text = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""  //Right SWipe label
            currencyTypeLabel.text = selectedCoin.token //Top label
            selectedCoinType = selectedCoin.token!
            //Cointype Prefix
            coinTypeLabel.text = ""
            coinTypeLabel.isHidden = true
            // Below Cointype Changes
            coinTypeChangedLabel.text = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""
            coinChangedvalueLabel.text = amountmanage?.0
            CoinAmountTextfield.text = amountmanage?.1
        }else{
            lblCoinType.text = selectedCoin.token
            currencyTypeLabel.text = UserDefaultManager.shared.defaultCurrency?.currencyName ?? "" //Top label
            selectedCoinType = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""
            //Cointype Prefix
            coinTypeLabel.text = UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? ""
            coinTypeLabel.isHidden = false
            
            // Below Cointype Changes
            coinTypeChangedLabel.text = selectedCoin.token
            coinChangedvalueLabel.text = amountmanage?.0
            CoinAmountTextfield.text = amountmanage?.1
            
        }
        amountmanage = (CoinAmountTextfield.text, coinChangedvalueLabel.text)
    }
    
    @IBAction func coinDetailTapped(_ sender: Any) {
        let sentItemVc = SentItemListingVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        sentItemVc.modalPresentationStyle = .overFullScreen
        sentItemVc.delegate = self
        sentItemVc.bISFromSendCoin = true
        self.present(sentItemVc, animated: true, completion: nil)
    }
    
    @IBAction func maxbuttonTapped(_ sender: Any) {
        if currencyTypeLabel.text == UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""{
            CoinAmountTextfield.text = "\(self.selectedCoin.balance?.roundToDecimal(4) ?? 0.0)"
            coinChangedvalueLabel.text = "\(self.selectedCoin.tokenbalance?.roundToDecimal(4) ?? 0.0)"
        } else {
            CoinAmountTextfield.text = "\(self.selectedCoin.tokenbalance?.roundToDecimal(4) ?? 0.0)"
            coinChangedvalueLabel.text = "\(self.selectedCoin.balance?.roundToDecimal(4) ?? 0.0)"
        }
        btnNext.alpha = 1
        btnNext.isEnabled = true
        amountmanage = (CoinAmountTextfield.text, coinChangedvalueLabel.text)
    }
    
    @IBAction func nextButtonTapped(_ sender: Any) {
        if(CoinAmountTextfield.text!.count > 0 &&  Float(CoinAmountTextfield.text!) == 0)
        {
            self.showAlertMessage(vc:self , titleStr: appName, messageStr: "Please enter amount")
            return
        } else {
            if currencyTypeLabel.text == UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""{
                if Float(CoinAmountTextfield.text ?? "") ?? 0.0 > selectedCoin.balance?.roundToDecimal(4) ?? 0.0 {
                    self.showAlertMessage(vc:self , titleStr: appName, messageStr: "You don't have sufficient balance")
                    return
                }
            } else {
                if Float(CoinAmountTextfield.text ?? "") ?? 0.0 > selectedCoin.tokenbalance?.roundToDecimal(4) ?? 0.0 {
                    self.showAlertMessage(vc:self , titleStr: appName, messageStr: "You don't have sufficient balance")
                    return
                }
            }
        }
        
        let recipantVC = SendCoinRecipientVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        recipantVC.modalPresentationStyle = .overFullScreen
        recipantVC.isNFTTransaction = false
        
        if currencyTypeLabel.text == UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""{
            self.createTransactionRequest.amountInCurrency = Float(CoinAmountTextfield.text ?? "")
            self.createTransactionRequest.amount =   Float(coinChangedvalueLabel.text!)
            
        } else {
            self.createTransactionRequest.amountInCurrency = Float(coinChangedvalueLabel.text ?? "")
            self.createTransactionRequest.amount = Float(CoinAmountTextfield.text!)
        }
        recipantVC.createTransaction = self.createTransactionRequest
        
        self.present(recipantVC, animated: true, completion: nil)
    }
}
extension SendCointVC :UITextFieldDelegate{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        
        let text = NSString(string: textField.text!).replacingCharacters(in: range, with: string)
        let enterAmount = Double(text)
        if !text.isEmpty && enterAmount != 0{
            btnNext.alpha = 1
            btnNext.isEnabled = true
        } else {
            btnNext.alpha = 0.7
            btnNext.isEnabled = false
        }
        
        if let dictrates = dictRates, let keyDictObj =  dictrates[selectedCoin.tokenApiId!], enterAmount != nil{
            let keyDict = keyDictObj as! [String :Any]
            if let amount = keyDict[UserDefaultManager.shared.defaultCurrency?.currencyKey ?? ""]
            {
                let bb = amount as! Double
                if currencyTypeLabel.text == UserDefaultManager.shared.defaultCurrency?.currencyName ?? "" {
                    let amntIndouble = Double(bb)
                    let calculated = enterAmount! / amntIndouble
                    coinChangedvalueLabel.text = String(format: "%.4f", calculated)
                } else {
                    let amntIndouble = Double(bb)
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

extension SendCointVC: SentItemListingVCProtocol {
    func updateSelectedItem(selectedItem: TokenItem) {
        self.selectedCoin = selectedItem
        setupUI()
    }
}
