//
//  SendCoinSummaryVC.swift
//  Wallet
//
//  Created by kaushal panchal on 04/04/22.
//

import UIKit
import UIView_Shimmer
import WalletCore
import EasyTipView
import SwiftUI
import HDWalletKit

class SendCoinSummaryVC: UIViewController {
    //MARK:- Declaration--------------------------------------------------------
    @IBOutlet weak var backgroundContentView    : UIView!
    @IBOutlet weak var sentAmountLabel          : UILabel!
    @IBOutlet weak var coinImageview            : UIImageView!
    @IBOutlet weak var coinValue                : UILabel!
    @IBOutlet weak var fromNameLabel            : UILabel!
    @IBOutlet weak var toNameLabel              : UILabel!
    @IBOutlet weak var networkFeesLabel         : UILabel!
    @IBOutlet weak var totalAmountLabel         : UILabel!
    @IBOutlet weak var infoButton: UIButton!
    var tipView = EasyTipView(text: "")
    var preferences = EasyTipView.Preferences()
    var createTransaction = CreateTransaction()
    let viewModel = SendListingViewModel()
    var privatekey:String?
    var gasfeetoken:Int64 = 1
    var isNFTSent:Bool!
    //MARK :- Life cycle--------------------------------------------------------
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.setTemplateWithSubviews(true, viewBackgroundColor: .systemBackground)
        //Fetch Privatekey
        if createTransaction.selectedCoin.network == CrybNetwork.sol.rawValue {
            privatekey = KeychainData.shared.getPrivateSolanaKey
        }
        else  if createTransaction.selectedCoin.network == CrybNetwork.btc.rawValue {
            privatekey = KeychainData.shared.getBTCPrivateKey
        }
        else
        {
            privatekey = KeychainData.shared.getETHPrivateKey
        }
        setupUI()
    }
    //MARK:- Private Functions--------------------------------------------------
    private func setupUI(){
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        fromNameLabel.text = createTransaction.from?.tokenAddressFormate()
        toNameLabel.text = createTransaction.to?.tokenAddressFormate()
        sentAmountLabel.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "")\(createTransaction.amountInCurrency ?? 0.0)"
        coinImageview.kf.setImage(with: URL(string: ApiManager.shared.getImageUrl(imageID: createTransaction.selectedCoin.imageId ?? 0)))
        coinValue.text = "\(createTransaction.amount ?? 0.0) \(createTransaction.selectedCoin.token ?? "")"
        
        //Fetch Estimated gas fee
        callEstimateGasFees()
        
        preferences.drawing.font = UIFont(name: "Karla-Regular", size: 13)!
        preferences.drawing.foregroundColor = .white
        preferences.drawing.backgroundColor =  UIColor(red: 86.0/255.0, green: 117.0/255.0, blue: 235.0/255.0, alpha: 1.0)
        preferences.drawing.arrowPosition = EasyTipView.ArrowPosition.top
        preferences.drawing.textAlignment = .left
        preferences.animating.dismissOnTap = true
        tipView = EasyTipView(text: "The maximum gas fee that may be used to complete this transaction", preferences: preferences)
        let gesture = UITapGestureRecognizer(target: self, action:  #selector(self.checkAction))
        self.view.addGestureRecognizer(gesture)
        
    }
    
    
    //MARK:- API call-----------------------------------------------------------
    /*Calculate gas fee for eth Transactio ------
     --*/
    func callEstimateGasFees(){
        SwiftLoader.show(vc: self)
        var requestParams = [String: Any]()
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["network"] = createTransaction.selectedCoin.network
        viewModel.callEstimateGasFeesApi(with: requestParams) { [self] response in
            self.view.setTemplateWithSubviews(false)
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let gasfees = Float(resultData.result?.maxGasFee ?? ""), let gasFeeInToken = Float(resultData.result?.maxGasFeeInToken ?? ""), let amountInCurrency = self.createTransaction.amountInCurrency, let amount = self.createTransaction.amount  {
                        
                        
                        if createTransaction.selectedCoin.network != CrybNetwork.btc.rawValue {
                            self.networkFeesLabel.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "")\(gasfees)"
                            self.createTransaction.amountInCurrency = (amountInCurrency.roundToDecimal(7) + gasfees)
                        }else{
                            self.networkFeesLabel.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "")\(gasFeeInToken)"
                            gasfeetoken = Int64(100000000*gasFeeInToken)
                        }
                        
                        
                        
                        self.createTransaction.amount =  amount.roundToDecimal(7)
                        self.totalAmountLabel.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "")\(self.createTransaction.amountInCurrency ?? 0.0)"
                    }
                }
            case .failure(let error):
                self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                break
                
            }
        }
    }
    
    
    //MARK:- API call for   Coin Sigin
    func callApiForCreateTransaction(){
        SwiftLoader.show(vc: self)
        
        viewModel.callCreateTransactionObjectApi(with: createTransaction.dictionary) { response in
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
                        sendingCoinProgressVC.network = self.createTransaction.selectedCoin.network ?? ""
                        sendingCoinProgressVC.address = self.createTransaction.selectedCoin.address ?? ""
                        sendingCoinProgressVC.signedTxn = signed.dataToHexString().addHexPrefix()
                        sendingCoinProgressVC.receipantAddress = self.createTransaction.to ?? ""
                        sendingCoinProgressVC.isNFTSent = false                        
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
    
    // Transaction creation for BITCOIN------------------------
    func callApiForCreateTransactionForBitcoin(){
        SwiftLoader.show(vc: self)
        
        viewModel.callCreateTransactionObjectforBTCApi(with: createTransaction.dictionary) { [self] response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let transactionBuild = resultData.result?.txnBuild{
                        print(transactionBuild)
                        //Step 1: - Generate Address
                        let utxoTxId = Data(hexString: transactionBuild.tx_hash!)! // latest utxo for sender, "txid" field from blockbook
                        let privatekey = PrivateKey(data: Data(hexString: self.privatekey!)!)//utxo api: https://github.com/trezor/blockbook/blob/master/docs/api.md#get-utxo
                        let address = CoinType.bitcoin.deriveAddress(privateKey: privatekey!)
                        
                        let utxo = BitcoinUnspentTransaction.with {
                            $0.outPoint.hash = Data(utxoTxId.reversed()) // reverse of UTXO tx id, Bitcoin internal expects network byte order
                            $0.outPoint.index = UInt32(transactionBuild.tx_output_n!)
                            // outpoint index of this this UTXO, "vout" field from blockbook utxo api
                            $0.outPoint.sequence = UINT32_MAX
                            $0.amount = Int64(exactly: transactionBuild.value!)!                            // value of this UTXO, "value" field from blockbook utxo api
                            $0.script = BitcoinScript.lockScriptForAddress(address: address, coin: .bitcoin).data // Build lock script from address or
                        }
                        let input = BitcoinSigningInput.with {
                            $0.hashType = BitcoinScript.hashTypeForCoin(coinType: .bitcoin)
                            $0.amount = Int64(100000000*createTransaction.amount!)
                            $0.byteFee = gasfeetoken
                            $0.toAddress = createTransaction.to ?? ""
                            //  $0.toAddress = "37au2UNpSH3PKVcmF2X2dJAbW5WLrpRTw4"
                            $0.changeAddress = createTransaction.from ?? "" // can be same sender address
                            $0.utxo = [utxo]
                            $0.privateKey = [privatekey!.data]
                        }
                        
                        let output: BitcoinSigningOutput = AnySigner.sign(input: input, coin: .bitcoin)
                        //   guard output.error.isEmpty else { return }
                        // encoded transaction to broadcast
                        print(output.encoded)
                        print("print Signed Hex = \(output.encoded.hexString)")
                        
                        let sendingCoinProgressVC = SendingCoinProgressVC.instantiate(fromAppStoryboard: .WalletPortfolio)
                        sendingCoinProgressVC.modalPresentationStyle = .overFullScreen
                        sendingCoinProgressVC.network = self.createTransaction.selectedCoin.network ?? ""
                        sendingCoinProgressVC.address = self.createTransaction.selectedCoin.address ?? ""
                        sendingCoinProgressVC.signedTxn = output.encoded.hexString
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
    func callApiForCreateTransactionSolana(){
        SwiftLoader.show(vc: self)
        
        viewModel.callCreateTransactionObjectApi(with: createTransaction.dictionary) { [self] response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let transactionBuild = resultData.result?.txnBuild{
                        
                        print(transactionBuild)
                        if let amount = transactionBuild.amount
                        {
                            self.signInForSolana(recentBlockhash: transactionBuild.recentBlockhash!, amount: UInt64(amount),mintaddress: transactionBuild.programId!)
                        }
                        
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
    //Solana signin--------------------------------------
    func signInForSolana(recentBlockhash:String, amount:UInt64,mintaddress:String){
        SwiftLoader.show(vc: self)
        
        let str = Data(hexString: self.privatekey!)
        let encodedString:String = Base58.encodeNoCheck(data: str!)
        let decodedBytes = Base58.decodeNoCheck( string: encodedString)!
        
        
        
        
        let privatekey = PrivateKey(data: Data(hexString: self.privatekey!)!)
        let publicKey = privatekey!.getPublicKeyEd25519()
        
        
        //Transfer object
        let solanatransfer = SolanaTransfer.with{
            $0.recipient = createTransaction.to!
            $0.value = amount
            
        }
        
        //Singning Input------------------
        
        let signerInput = SolanaSigningInput.with{
            $0.recentBlockhash = recentBlockhash
            $0.privateKey = decodedBytes
            $0.transferTransaction = solanatransfer
            
        }
        
        
        //Signing output
        let output: SolanaSigningOutput = AnySigner.sign(input: signerInput, coin: .solana)
        
        
        
        
        print(" data hex:   ", output.encoded)
        
        let sendingCoinProgressVC = SendingCoinProgressVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        sendingCoinProgressVC.modalPresentationStyle = .overFullScreen
        sendingCoinProgressVC.network = self.createTransaction.selectedCoin.network ?? ""
        sendingCoinProgressVC.address = self.createTransaction.selectedCoin.address ?? ""
        sendingCoinProgressVC.signedTxn = output.encoded
        sendingCoinProgressVC.isNFTSent = false
        sendingCoinProgressVC.receipantAddress = self.createTransaction.to ?? ""
        self.present(sendingCoinProgressVC, animated: true, completion: nil)
    }
    
    //MARK:- Action Methods-----------------------------------------------------
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func backArrowButtonTapped(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func sendButtonTapped(_ sender: Any) {
        //        if createTransaction.from?.compare(createTransaction.to ?? "", options: .caseInsensitive) == .orderedSame {
        //            self.showAlertMessage(vc: self, titleStr: "Error", messageStr: "You can't sent amount to yourself.")
        //        } else {
        if createTransaction.selectedCoin.network == CrybNetwork.sol.rawValue {
            self.callApiForCreateTransactionSolana()
        } else if createTransaction.selectedCoin.network == CrybNetwork.btc.rawValue {
            self.callApiForCreateTransactionForBitcoin()
        } else {
            self.callApiForCreateTransaction()
        }
    }
    @IBAction func infoButtonTapped(_ sender: Any) {
        tipView.show(forView: infoButton, withinSuperview: self.view)
    }
    
    @objc func checkAction(sender : UITapGestureRecognizer) {
        tipView.dismiss()
    }
    
}
