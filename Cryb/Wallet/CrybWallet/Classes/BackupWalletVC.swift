//
//  BackupWalletVC.swift
//  Wallet
//
//  Created by Varsha Parmar on 23/03/22.
//

import UIKit
import CryptoKit
import WalletCore
import SwiftUI
//import BitcoinKit
//import BitcoinCore
//import SwiftBTC
//import BitcoinKit
//import HSBitcoinKit

//MARK:- Customize Mnemonic colection layout------------------
open class CustomViewFlowLayout: UICollectionViewFlowLayout {
    
    let cellSpacing:CGFloat = 2
    
    open override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let superAttributes = super.layoutAttributesForElements(in: rect) else { return nil }
               // Copy each item to prevent "UICollectionViewFlowLayout has cached frame mismatch" warning
               guard let attributes = NSArray(array: superAttributes, copyItems: true) as? [UICollectionViewLayoutAttributes] else { return nil }
               
               // Constants
               let leftPadding: CGFloat = 8
               let interItemSpacing = minimumInteritemSpacing
               
               // Tracking values
               var leftMargin: CGFloat = leftPadding // Modified to determine origin.x for each item
               var maxY: CGFloat = -1.0 // Modified to determine origin.y for each item
               var rowSizes: [[CGFloat]] = [] // Tracks the starting and ending x-values for the first and last item in the row
               var currentRow: Int = 0 // Tracks the current row
               attributes.forEach { layoutAttribute in
                   
                   // Each layoutAttribute represents its own item
                   if layoutAttribute.frame.origin.y >= maxY {
                       
                       // This layoutAttribute represents the left-most item in the row
                       leftMargin = leftPadding
                       
                       // Register its origin.x in rowSizes for use later
                       if rowSizes.count == 0 {
                           // Add to first row
                           rowSizes = [[leftMargin, 0]]
                       } else {
                           // Append a new row
                           rowSizes.append([leftMargin, 0])
                           currentRow += 1
                       }
                   }
                   
                   layoutAttribute.frame.origin.x = leftMargin
                   
                   leftMargin += layoutAttribute.frame.width + interItemSpacing
                   maxY = max(layoutAttribute.frame.maxY, maxY)
                   
                   // Add right-most x value for last item in the row
                   rowSizes[currentRow][1] = leftMargin - interItemSpacing
               }
               
               // At this point, all cells are left aligned
               // Reset tracking values and add extra left padding to center align entire row
               leftMargin = leftPadding
               maxY = -1.0
               currentRow = 0
               attributes.forEach { layoutAttribute in
                   
                   // Each layoutAttribute is its own item
                   if layoutAttribute.frame.origin.y >= maxY {
                       
                       // This layoutAttribute represents the left-most item in the row
                       leftMargin = leftPadding
                       
                       // Need to bump it up by an appended margin
                       let rowWidth = rowSizes[currentRow][1] - rowSizes[currentRow][0] // last.x - first.x
                       let appendedMargin = (collectionView!.frame.width - leftPadding  - rowWidth - leftPadding) / 2
                       leftMargin += appendedMargin
                       
                       currentRow += 1
                   }
                   
                   layoutAttribute.frame.origin.x = leftMargin
                   
                   leftMargin += layoutAttribute.frame.width + interItemSpacing
                   maxY = max(layoutAttribute.frame.maxY, maxY)
               }
               
               return attributes
    }
}

class BackupWalletVC: UIViewController {
    
    //MARK:- OutDeclaration-----------------------------------
    @IBOutlet weak var btnSubmit: UIButton!
    @IBOutlet weak var viewSlide: UIView!
    @IBOutlet weak var lblmnemonic: UILabel!
    @IBOutlet weak var btnCheck: UIButton!
    @IBOutlet weak var btncheck2: UIButton!
    @IBOutlet weak var btncheck3: UIButton!
    @IBOutlet weak var mnemonicCollectionView: UICollectionView!
    
    
    let columnLayout = CustomViewFlowLayout()
    let imgNotSelected = UIImage.init(named: "Ellipse 83")
    let imgSelected = UIImage.init(named: "check-mark")
    var publicKey = String()//"zone valley term hospital ordinary sudden online strong trade repeat curve assist"
   
    var mnemonicArray = [String]()
    var privateKeyToKeychain = [String: Any]()
    var publicKeyToKeychain = [String: String]()
    var arrpublicekys = [Walletobj]()
    var strBTCAddress:String!
    // MARK: - Life Cycle---------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
      //Custom collection  flow layout setup--------
        mnemonicCollectionView.collectionViewLayout = columnLayout
        mnemonicCollectionView.contentInsetAdjustmentBehavior = .always
    
        //Manage default UI
        btnCheck.setImage(imgNotSelected, for: .normal)
        btncheck2.setImage(imgNotSelected, for: .normal)
        btncheck3.setImage(imgNotSelected, for: .normal)
        btnSubmit.alpha = 0.5
        btnSubmit.isEnabled = false
        createWallet()

        //To observe screenshot taken
        NotificationCenter.default.addObserver(self, selector: #selector(takenScreenshot), name: UIApplication.userDidTakeScreenshotNotification, object: nil)
        
        // Do any additional setup after loading the view.
    }
    // MARK: - private  Functions----------------------------------------------------
    @objc func takenScreenshot()
    {
        self.showAlertMessage(vc: self, titleStr: "Warning!!", messageStr: "It isn’t safe to take screenshot of secret phrase")
    }

//    func CheckBTC() -> String {
//        do {
//            let bkit = try BitcoinKit.init(withWords: self.mnemonicArray, bip: .bip44, walletId: publicKey, syncMode: .api, networkType: .testNet, confirmationsThreshold: 2, logger: .none)
//            let privateky = bkit.receiveAddress
//            let publickey = try bkit.receivePublicKey()
//            strBTCAddress = bkit.network.privateKey.description
//            print("print bitcoin response = \(bkit.receiveAddress())")
//            return bkit.receiveAddress()
//        } catch let error  {
//            return ""
//            print(error)
//        }
//
//    }
    func createWallet()
    {
    
        let solanac = CoinType.solana
        let walletOBJ = HDWallet(strength: 128, passphrase: "")
        publicKey =   walletOBJ!.mnemonic
        mnemonicArray = publicKey.components(separatedBy: " ")
        print("mnemonic  = \(publicKey)")
        //Bitcojn key derivation for testnet ----------------------
        let spkey = walletOBJ?.getKey(coin: solanac, derivationPath: "m/44'/501'/0'/0'")
        let saddress = solanac.deriveAddress(privateKey: spkey!)
        
     
      
        
        
        //Created arr of public key -----------
        arrpublicekys.append(Walletobj(walletId: walletOBJ!.getAddressForCoin(coin: .ethereum), wallet_network: CrybNetwork.bep.rawValue))
        arrpublicekys.append(Walletobj(walletId: walletOBJ!.getAddressForCoin(coin: .ethereum), wallet_network: CrybNetwork.erc.rawValue))
        arrpublicekys.append(Walletobj(walletId: walletOBJ!.getAddressForCoin(coin: .ethereum), wallet_network: CrybNetwork.poly.rawValue))
        arrpublicekys.append(Walletobj(walletId: walletOBJ!.getAddressForCoin(coin: .bitcoin), wallet_network: CrybNetwork.btc.rawValue))
        arrpublicekys.append(Walletobj(walletId: walletOBJ!.getAddressForCoin(coin: .solana), wallet_network: CrybNetwork.sol.rawValue))
      //  arrpublicekys.append(Walletobj(walletId: saddress, wallet_network: CrybNetwork.sol.rawValue))
       // arrpublicekys.append(Walletobj(walletId: self.CheckBTC(), wallet_network: CrybNetwork.btc.rawValue))
       // let btnnc = walletOBJ!.getAddressForCoin(coin: .bitcoin)

        
        //Creating request to save wallet for all network
        publicKeyToKeychain[CrybNetwork.bep.rawValue] = walletOBJ!.getAddressForCoin(coin: .ethereum)
      //  publicKeyToKeychain[CrybNetwork.sol.rawValue] = saddress
        publicKeyToKeychain[CrybNetwork.sol.rawValue] = walletOBJ!.getAddressForCoin(coin: .solana)
        publicKeyToKeychain[CrybNetwork.btc.rawValue] = walletOBJ!.getAddressForCoin(coin: .bitcoin)
        
        //Fetching Private key for singin process-----------------
        privateKeyToKeychain[CrybNetwork.bep.rawValue] = walletOBJ!.getKeyForCoin(coin: .ethereum).data.hexString
        privateKeyToKeychain[CrybNetwork.sol.rawValue] =  walletOBJ!.getKeyForCoin(coin: .solana).data.hexString
       // privateKeyToKeychain[CrybNetwork.sol.rawValue] =  spkey!.data.hexString
        privateKeyToKeychain[CrybNetwork.btc.rawValue] =  walletOBJ!.getKeyForCoin(coin: .bitcoin).data.hexString
        
        
        //Just for some static work ----------------
     
        mnemonicCollectionView.reloadData()
        
        
        //Trying with different library for bitcoin testnet -----------------------
      //  self.forBitcoin()
    }
    func checkedAll()  {
        if (btncheck3.image(for: .normal) == imgSelected  &&  btncheck2.image(for: .normal) == imgSelected) && btnCheck.image(for: .normal) == imgSelected{
            btnSubmit.alpha = 1
            btnSubmit.isEnabled = true
            
        }else
        {
            btnSubmit.alpha = 0.5
            btnSubmit.isEnabled = false
        }
    }
  
    // MARK: - Action methods------------------------------------------------------
    @IBAction func clickAgree(_ sender: Any) {
        
        if(btnCheck.image(for: .normal) == imgSelected)
        {
            btnCheck.setImage(imgNotSelected, for: .normal)
        }else
        {
            btnCheck.setImage(imgSelected, for: .normal)
            
        }
        checkedAll()
        
    }
    @IBAction func clickCopyPhrase(_ sender: Any) {
        UIPasteboard.general.string = mnemonicArray.joined(separator: ", ")
        self.showToast(toastMessage: "Copied",0.4)
    }
    @IBAction func clickAgree2(_ sender: Any) {
        if(btncheck2.image(for: .normal) == imgSelected)
        {
            btncheck2.setImage(imgNotSelected, for: .normal)
        }else
        {
            btncheck2.setImage(imgSelected, for: .normal)
            
        }
        checkedAll()
    }
    @IBAction func click_Agree3(_ sender: Any) {
        if(btncheck3.image(for: .normal) == imgSelected)
        {
            btncheck3.setImage(imgNotSelected, for: .normal)
        }else
        {
            btncheck3.setImage(imgSelected, for: .normal)
            
        }
        
        checkedAll()
    }
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func clickCopyToClipboard(_ sender: Any) {
        
        if((btnCheck.image(for: .normal) == imgSelected && btncheck2.image(for: .normal) == imgSelected) && btncheck3.image(for: .normal) == imgSelected)
        {
            
            
            let vcOBj = self.storyboard?.instantiateViewController(withIdentifier:ControllerIdentifier.VCRecoveryWallet) as! RecoveryPhaseWallet
            
            vcOBj.privateKeyToKeychain = self.privateKeyToKeychain
            vcOBj.publicKeyAddress = self.publicKeyToKeychain
            vcOBj.mnemonicArray = mnemonicArray
            vcOBj.arrpublicekys = self.arrpublicekys
            self.present(vcOBj, animated: true, completion: nil)
        }else
        {
            self.showAlertMessage(vc: self, titleStr: appName, messageStr: AppMessages.termValidation)
        }
        
    }
    @IBAction func clickAlreadyHaveAccount(_ sender: Any) {
        let vcOBj = self.storyboard?.instantiateViewController(withIdentifier:ControllerIdentifier.VCImportWallet) as! ImportWalletVC
        self.present(vcOBj, animated: true, completion: nil)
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


//MARK:- Mnemonic Layout with collctionview -------------------------------------------------------
extension BackupWalletVC: UICollectionViewDelegate,UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let string = mnemonicArray[indexPath.row]
        // your label font.
        let font = UIFont.systemFont(ofSize: 14)
        let fontAttribute = [NSAttributedString.Key.font: font]
        // to get the exact width for label according to ur label font and Text.
        let size = string.size(withAttributes: fontAttribute)
        let width = size.width
        return CGSize(width:width+40, height: 32)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return mnemonicArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MnemonicCollectionViewCell", for: indexPath) as! MnemonicCollectionViewCell
        let label1 = cell.viewWithTag(201) as! UILabel
        label1.text = "\(indexPath.item + 1). \(mnemonicArray[indexPath.item])"
        return cell
    }
}
extension BackupWalletVC: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 4
    }
}
class MnemonicCollectionViewCell: UICollectionViewCell {
}
