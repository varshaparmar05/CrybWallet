//
//  RecoveryPhaseWallet.swift
//  Wallet
//
//  Created by Varsha Parmar on 23/03/22.
//

import UIKit
import CryptoKit
import IQKeyboardManagerSwift
import Alamofire

class RecoveryPhaseWallet: UIViewController, UITextViewDelegate {
    
    
    @IBOutlet weak var mnemonicCollectionView: UICollectionView!
    
    @IBOutlet weak var mnemonicCollectionView1: UICollectionView!
    var mnemonicArray = [String]()
    var mnemonicfinal = [String]()
    var mnemonicToSet = [String]()
    var mnemonicKey = String()
    
    @IBOutlet weak var lblOrderError: UILabel!
    @IBOutlet weak var viewSlide: UILabel!
    let columnLayout = CustomViewFlowLayout()
    let columnLayout1 = CustomViewFlowLayout()
    var arrpublicekys : [Walletobj]!
    
    var publicKeyAddress : [String:String]!
    var privateKeyToKeychain : [String:Any]!
    
    // MARK: - Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        mnemonicCollectionView1.collectionViewLayout = columnLayout
        mnemonicCollectionView1.contentInsetAdjustmentBehavior = .always
        
        mnemonicCollectionView.collectionViewLayout = columnLayout1
        mnemonicCollectionView.contentInsetAdjustmentBehavior = .always
        
        // binding()
        mnemonicToSet = mnemonicArray.shuffled()
        print("print mmmmm = \(mnemonicToSet)")
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(takenScreenshot), name: UIApplication.userDidTakeScreenshotNotification, object: nil)
        
        
        //  self.Savepublic()
    }
    
    //MARK:- Private methods-------
    @objc func takenScreenshot()
    {
        self.showAlertMessage(vc: self, titleStr: "Warning!!", messageStr: "It isn’t safe to take screenshot of secret phrase ")
        
    }
    
    func Savepublic()
    {
        
        let finalpara = MnemonicRequest(wallets:arrpublicekys, user_reference_id: UIDevice.current.identifierForVendor!.uuidString)
        print("Final Param = \(finalpara)")
        
        AF.request((ApiManager.shared.apiServerPoints?.rawValue ?? "") + ApiManager.ApiEndPoints.createWallet.rawValue,
                   method: .post,
                   parameters: finalpara,
                   encoder: JSONParameterEncoder.default).response { response in
            
            print(response.response?.statusCode)
            
            switch response.result {
            case .success:
                if let data = response.data {
                    print(data)
                    // Convert This in JSON
                    do {
                        let responseDecoded = try JSONDecoder().decode(MnemonicResponse.self, from: data)
                        print("USER: ", responseDecoded.result, "Etc...")
                        
                        self.openAlertWithAction(title: appName, message: AppMessages.walletCreated, alertStyle: .alert, actionTitles: [AppMessages.AlertActiontitle.ok], actionStyles: [.default], actions: [
                            { [self]   _ in
                                
                                KeychainData.shared.setEthPrivateKey(key: privateKeyToKeychain["BEP-20"] as! String)
                                KeychainData.shared.setPrivateSolanaKey(key: privateKeyToKeychain["SOL-20"] as! String)
                                KeychainData.shared.setPrivateBTCKey(key: privateKeyToKeychain["BTC"] as! String)
 
                                UserDefaultManager.shared.groupID = responseDecoded.result.multiCoinWalletGroupID
                                view.window?.rootViewController?.dismiss(animated: true, completion: nil)

                            }])
                    }catch let error as NSError{
                        print(error)
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                        
                    }
                    
                }
            case .failure(let error):
                print("Error:", error)
                self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
            }
            print("reewqeqweqweqeq")
            debugPrint(response)
        }
        
        //s://httpbin.org/get?category=Movies&genre=Action
    }
    //To validate mnemonic
    func validate() -> Bool {
        if (mnemonicfinal.count > 0)
        {
            let mnemonicString = mnemonicfinal.joined(separator: ", ")
            mnemonicKey = mnemonicString.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: " ")
            
            print(mnemonicKey)
            return    isKeyMatching(key: mnemonicKey)
            
        }else {
            
            
            self.showAlertMessage(vc: self, titleStr: appName, messageStr: AppMessages.inMnemonicValidationforRecovery)
            return false
        }
        
        
    }
    //checking for matching -
    func isKeyMatching(key: String) -> Bool {
        
        if mnemonicfinal == mnemonicArray {
            return true
        }else
        {
            return false
        }
    }
    //View model and view binding
    
    // MARK: - Functions
    @IBAction func clickSubmit(_ sender: Any) {
        
        if validate() {
            
            
            self.Savepublic()
            
            
        } else {
            
            self.showAlertMessage(vc: self, titleStr: appName, messageStr: AppMessages.inCorrectMnemonic)
        }
        
        
    }
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func clickAlreadyHaveAccount(_ sender: Any) {
        let vcOBj = self.storyboard?.instantiateViewController(withIdentifier:ControllerIdentifier.VCImportWallet) as! ImportWalletVC
        self.present(vcOBj, animated: true, completion: nil)
    }
}



extension RecoveryPhaseWallet: UICollectionViewDelegate,UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == self.mnemonicCollectionView {
            return mnemonicfinal.count
        }else
        {
            return mnemonicToSet.count
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MnemonicCollectionViewCell", for: indexPath) as! MnemonicCollectionViewCell
        
        let label1 = cell.viewWithTag(201) as! UILabel
        //  label1.text = "\(indexPath.item + 1).   \(mnemonicArray[indexPath.item])"
        
        
        if collectionView == self.mnemonicCollectionView
        {
            label1.text = "\(indexPath.row+1). \(mnemonicfinal[indexPath.item])"
        }
        else
        {
            let item = mnemonicToSet[indexPath.item]
            if item == "0" {
                label1.text = ""
            }else
            {
                label1.text = "\(mnemonicToSet[indexPath.item])"
                
            }
        }
        
        
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        lblOrderError.text = ""
        var strItem = ""
        if collectionView == self.mnemonicCollectionView {
            
            strItem = mnemonicfinal[indexPath.item]
            mnemonicToSet.append(strItem)
            mnemonicfinal.remove(at: indexPath.item)
        }
        else
        {
            strItem = mnemonicToSet[indexPath.item]
            mnemonicfinal.append(strItem)
            mnemonicToSet.remove(at: indexPath.item)
            
        }
        if mnemonicfinal.count>0 && mnemonicArray.firstIndex(of: strItem) != mnemonicfinal.firstIndex(of: strItem) {
            lblOrderError.textColor = UIColor.red
            lblOrderError.text = "Invalid combination. Try again!"
            
        }
        
        if mnemonicfinal == mnemonicArray {
            lblOrderError.textColor = UIColor.systemGreen
            lblOrderError.text = "Well Done !!"
        }
        
        
        mnemonicCollectionView.reloadData()
        mnemonicCollectionView1.reloadData()
    }
}

extension RecoveryPhaseWallet: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
    
    //    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
    //        return 4
    //    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        var str = ""
        if collectionView == self.mnemonicCollectionView {
            str = mnemonicfinal[indexPath.row]
        }
        else
        {
            str = mnemonicToSet[indexPath.row]
        }
        let font = UIFont.systemFont(ofSize: 14)
        let fontAttribute = [NSAttributedString.Key.font: font]
        
        // to get the exact width for label according to ur label font and Text.
        let size = str.size(withAttributes: fontAttribute)
        
        // some extraSpace give if like so.
        // let extraSpace : CGFloat = 8.0
        let width = size.width
        return CGSize(width:width+40, height: 32)
    }
    
    
}
