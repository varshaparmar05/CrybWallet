//
//  BuySuccessTransactionVC.swift
//  CrybWallet
//
//  Created by Varsha Parmar on 18/04/22.
//

import UIKit

class BuySuccessTransactionVC: UIViewController {
    @IBOutlet weak var backgroundContentView    : UIView!
   var issuccess = false
    @IBOutlet weak var lblPurchaseStatus: UILabel!
    @IBOutlet weak var lblInstructions: UILabel!
    @IBOutlet weak var logoImage: UIImageView!
    @IBOutlet weak var tryAgainButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        lblPurchaseStatus.text = issuccess ? "Successful!" : "Payment Failed"
        lblInstructions.text = issuccess ? "Your purchase was successful" : "Oops! Something went wrong.  Try again"
        logoImage.image = UIImage(named: issuccess ? "success" : "failure")
    }
    
    @IBAction func viewTransaction(_ sender: Any) {
        let trasactionsDetailsVC = TrasactionsDetailsVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        trasactionsDetailsVC.modalPresentationStyle = .overFullScreen
        self.present(trasactionsDetailsVC, animated: true, completion: nil)
    }
    
    @IBAction func close(_ sender: Any) {
        view.window?.rootViewController?.dismiss(animated: true, completion: nil)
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
