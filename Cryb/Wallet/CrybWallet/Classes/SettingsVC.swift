//
//  SettingsVC.swift
//  Cryb
//
//  Created by kaushal panchal on 27/06/22.
//

import UIKit
protocol SettingsVCProtocol {
    func refreshWalletview()
}
class SettingsVC: UIViewController {
    var delegate:SettingsVCProtocol?
    var userstore :UserStore!
    @IBOutlet weak var changeCurrencyView: UIView!
    @IBOutlet weak var transactionHistoryView: UIView!
    @IBOutlet weak var selectedCurrencyLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        selectedCurrencyLabel.text = UserDefaultManager.shared.defaultCurrency?.currencyName ?? ""
    }
    override func viewDidLayoutSubviews() {
        self.navigationController?.isNavigationBarHidden = true
        DispatchQueue.main.async {
            self.addBorderGradient(to: self.changeCurrencyView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
            self.addBorderGradient(to: self.transactionHistoryView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
        }
    }
    @IBAction func clickClose(_ sender: Any) {
        self.delegate?.refreshWalletview()
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func transactionHistoryTapped(_ sender: Any) {
        let transactionHistoryVC = TransactionHistoryVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        self.navigationController?.pushViewController(transactionHistoryVC, animated: true)
    }
    
    @IBAction func ChangeCurrencyTapped(_ sender: Any) {
        let currencyListingVC = CurrencyListingVC.instantiate(fromAppStoryboard: .Wallet)
        currencyListingVC.userstore = userstore
        self.navigationController?.pushViewController(currencyListingVC, animated: true)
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
