//
//  CreateWalletVC.swift
//  Wallet
//
//  Created by Varsha Parmar on 24/03/22.
//

import UIKit

class CreateWalletVC: UIViewController {

    // MARK: - Declaration
    @IBOutlet weak var viewSlide: UIView!
    @IBOutlet weak var cnstHeight: NSLayoutConstraint!
    var userid:String!
    var userstore :UserStore!
    // MARK: - Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.intialSetup()
        // Do any additional setup after loading the view.
        
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        reloadWalletIfRequire()
    }
    
    func reloadWalletIfRequire() {
        if(UserDefaultManager.shared.groupID.count > 0) {
            print("Current group id = \(UserDefaultManager.shared.groupID)")
            let storyboard = UIStoryboard(name: StoryboardName.wallet, bundle: Bundle.main)
            let walletVC = storyboard.instantiateViewController(identifier: ControllerIdentifier.VCWallet) as WalletVC
            walletVC.userstore = userstore
            walletVC.userid = userid
            self.navigationController?.setViewControllers([walletVC], animated: false)
        }
    }
 
    // MARK: - Functions
    
    func intialSetup()
    {
        viewSlide.roundCorners([.topLeft,.topRight], radius: 20)
    }
    // MARK: - Action methods--------
    @IBAction func clickCreateWallet(_ sender: Any) {
       
        let vcOBj = self.storyboard?.instantiateViewController(withIdentifier:ControllerIdentifier.VCBackupWallet) as! BackupWalletVC
        
        self.present(vcOBj, animated: true, completion: nil)
     //   self.navigationController?.pushViewController(vcOBj, animated: true)
    }
    
    @IBAction func clickAlreadyHaveAccount(_ sender: Any) {
        
        let vcOBj = self.storyboard?.instantiateViewController(withIdentifier:ControllerIdentifier.VCImportWallet) as! ImportWalletVC
      //  let nav = UINavigationController(rootViewController: vcOBj)
      //  self.present(nav, animated: true)
      //  self.navigationController?.pushViewController(vcOBj, animated: true)
       self.present(vcOBj, animated: true, completion: nil)
    }
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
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
