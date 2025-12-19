//
//  SearchActiveVC.swift
//  Wallet
//
//  Created by Varsha Parmar on 05/04/22.
//

import UIKit

class SearchActiveVC: UIViewController {
    @IBOutlet weak var backgroundContentView    : UIView!
    @IBOutlet weak var searchBar   : UITextField! {
        didSet {
            searchBar.setLeftPaddingPoints(20.0)
            searchBar.setupRightImage(imageName: "magnifying-glass")
            searchBar.attributedPlaceholder = NSAttributedString(
                string: "Search Cryptos...", attributes: [NSAttributedString.Key.foregroundColor: UIColor(red: 22.0/255.0, green: 28.0/255.0, blue: 38.0/255.0, alpha: 1.0)]
            )
        }
    }

    @IBOutlet weak var receiveItemListTableview    : UITableView! {
        didSet {
            receiveItemListTableview.register(UINib(nibName: "CoinItemCell", bundle: nil), forCellReuseIdentifier: "CoinItemCell")
            receiveItemListTableview.estimatedRowHeight = 75
        }
    }
   
    var arrTokens = [TokenItem]()
    var tempArrayToken = [TokenItem]()
    let viewModel = ReceiveListingViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupUI()
    }
    
    private func setupUI(){
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        searchBar.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)

        callReceivedListApi()
    }
    
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    private func callReceivedListApi() {
        var requestParams = [String: Any]()
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["include_zero_balance_also"] = true
        requestParams["multi_coin_wallet_group_id"] = UserDefaultManager.shared.groupID
        SwiftLoader.show(vc: self)
        viewModel.callReceivedItemListApi(with: requestParams) { response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let tokens = resultData.result?.balances {
                        self.arrTokens = tokens
                        self.tempArrayToken = tokens
                    }
                }
                self.receiveItemListTableview.reloadData()
                case .failure(let error):
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                    break

            }
        }
    }
    @objc func textFieldDidChange(_ textField: UITextField) {
        if self.tempArrayToken.count > 0 {
            self.arrTokens = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines).count ?? 0 > 0 ? self.tempArrayToken.filter {
                return $0.tokenApiId?.range(of: textField.text ?? "", options: .caseInsensitive) != nil || $0.token?.range(of: textField.text ?? "", options: .caseInsensitive) != nil || $0.name?.range(of: textField.text ?? "", options: .caseInsensitive) != nil
            } : self.tempArrayToken
            self.receiveItemListTableview.reloadData()
        }
    }
    
}

extension SearchActiveVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arrTokens.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: CoinItemCell.self), for: indexPath) as! CoinItemCell
        cell.selectionStyle = .none
        cell.setupCellItem(model: self.arrTokens[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let portfolioPopup = PortfolioItemSelectedPopupVC.instantiate(fromAppStoryboard: .WalletPortfolio) as PortfolioItemSelectedPopupVC
       // let token = self.ArrPortfolio![indexPath.row]
       // portfolioPopup.ba
        let token = self.arrTokens[indexPath.row]
      
            portfolioPopup.selectedCoin = token
        
        self.presentPanModal(portfolioPopup)
    }
}

