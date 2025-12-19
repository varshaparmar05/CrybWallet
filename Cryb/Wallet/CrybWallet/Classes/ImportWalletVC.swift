//
//  ImportWalletVC.swift
//  Wallet
//
//  Created by Varsha Parmar on 24/03/22.
//

import UIKit
import CryptoKit
import WalletCore
//import BitcoinKit
class ImportWalletVC: UIViewController {
    //MARK:- Declaration--------------------------------------------------------
    @IBOutlet weak var txtMnemonic: UITextView!
    var arrprivatekey = [Wallet]()
    let viewModel = WalletViewModel()
    var strPublicKey:String!
    var privateKeyToKeychain = [String: Any]()
    var publicKeyToKeychain = [String: String]()
    
    //MARK:- Life cycle---------------------------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    //MARK:- Private API call--------------------------------------------------
    func validate() {
        guard let mnemonicString = txtMnemonic.text,mnemonicString.count > 0 else {
            self.showAlertMessage(vc: self, titleStr: appName, messageStr: AppMessages.inMnemonicValidation)
            return
        }
        strPublicKey = mnemonicString.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: " ")
        isKeyMatching(key: strPublicKey)
        self.callGroupAPI()
    }
    func isKeyMatching(key: String) {
        
        
        let solanac = CoinType.solana
        
        //Bitcojn key derivation for testnet ----------------------
        
        if let walletOBJ = HDWallet(mnemonic: key, passphrase: "")
        {
            let spkey = walletOBJ.getKey(coin: solanac, derivationPath: "m/44'/501'/0'/0'")
            let saddress = solanac.deriveAddress(privateKey: spkey)
            //Creating request to save wallet for all network
            publicKeyToKeychain[CrybNetwork.bep.rawValue] = walletOBJ.getAddressForCoin(coin: .ethereum)
            //   publicKeyToKeychain[CrybNetwork.sol.rawValue] = saddress
            publicKeyToKeychain[CrybNetwork.sol.rawValue] = walletOBJ.getAddressForCoin(coin: .solana)
            publicKeyToKeychain[CrybNetwork.btc.rawValue] = walletOBJ.getAddressForCoin(coin: .bitcoin)
            
            //Fetching Private key for singin process-----------------
            privateKeyToKeychain[CrybNetwork.bep.rawValue] = walletOBJ.getKeyForCoin(coin: .ethereum).data.hexString
            
            privateKeyToKeychain[CrybNetwork.btc.rawValue] =  walletOBJ.getKeyForCoin(coin: .bitcoin).data.hexString
            //      privateKeyToKeychain[CrybNetwork.sol.rawValue] =  spkey.data.hexString
            privateKeyToKeychain[CrybNetwork.sol.rawValue] =  walletOBJ.getKeyForCoin(coin: .solana).data.hexString
            
            print("print solana private key = \(privateKeyToKeychain)")
        }else
        {
            self.showAlertMessage(vc: self, titleStr: appName, messageStr: AppMessages.inCorrectMnemonic)
        }
        
    }
    //MARK:- Action methods-----------------------------------------------------
    @IBAction func clickImportWallet(_ sender: Any)
    {
        validate()
    }
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    //MARK:- API Call-----------------------------------------------------------
    private func callGroupAPI() {
        var requestParams = [String: Any]()
        requestParams["public_id"] =   publicKeyToKeychain[CrybNetwork.bep.rawValue]
        viewModel.callGroupAPI(with: requestParams) {  response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let grps = resultData.result.walletGroupId {
                        if grps != "" {
                            self.openAlertWithAction(title: appName, message: AppMessages.walletImported, alertStyle: .alert, actionTitles: [AppMessages.AlertActiontitle.ok], actionStyles: [.default], actions: [
                                { [self]   _ in
                                    UserDefaultManager.shared.groupID = grps
                                    KeychainData.shared.setEthPrivateKey(key: privateKeyToKeychain[CrybNetwork.bep.rawValue] as! String)
                                    KeychainData.shared.setPrivateSolanaKey(key: privateKeyToKeychain[CrybNetwork.sol.rawValue] as! String)
                                    KeychainData.shared.setPrivateBTCKey(key: privateKeyToKeychain[CrybNetwork.btc.rawValue] as! String)
                                    
                                    view.window?.rootViewController?.dismiss(animated: true, completion: nil)
                                }])
                        } else {
                            self.showAlertMessage(vc: self, titleStr: appName, messageStr: AppMessages.inCorrectMnemonic)
                        }
                    }
                }
            case .failure(_):
                break
            }
        }
    }
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */
    
}
