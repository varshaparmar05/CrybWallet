//
//  BuyItemListingVC.swift
//  Wallet
//
//  Created by Varsha Parmar on 05/04/22.
//

import UIKit
import UIView_Shimmer

class BuyItemListingVC: UIViewController {
    @IBOutlet weak var backgroundContentView    : UIView!
    var delegate:SentItemListingVCProtocol?
    @IBOutlet weak var searchBar   : UITextField! {
        didSet {
            searchBar.setLeftPaddingPoints(20.0)
            searchBar.setupRightImage(imageName: "magnifying-glass")
            searchBar.attributedPlaceholder = NSAttributedString(
                string: "Search Cryptos...", attributes: [NSAttributedString.Key.foregroundColor: UIColor(red: 22.0/255.0, green: 28.0/255.0, blue: 38.0/255.0, alpha: 1.0)]
            )
        }
    }

    @IBOutlet weak var buyListTableview    : UITableView! {
        didSet {
            buyListTableview.register(UINib(nibName: "CoinItemCell", bundle: nil), forCellReuseIdentifier: "CoinItemCell")
            buyListTableview.estimatedRowHeight = 75
        }
    }
    private var isLoading = true {
         didSet {
             buyListTableview.isUserInteractionEnabled = !isLoading
             buyListTableview.reloadData()
         }
     }
    var bISFromSendCoin = false
    
    var arrTokens : [TokenItem]?
    var tempArrayToken = [TokenItem]()
    let viewModel = ReceiveListingViewModel()
    let refreshControl = UIRefreshControl()
    override func viewDidLoad() {
        super.viewDidLoad()
        isLoading = true
        buyListTableview.setTemplateWithSubviews(true)
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
           refreshControl.addTarget(self, action: #selector(self.refresh(_:)), for: .valueChanged)
        buyListTableview.addSubview(refreshControl) // not required
        // Do any additional setup after loading the view.
        setupUI()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    @objc func refresh(_ sender: AnyObject) {
        self.callBuyListApi()
       // Code to refresh table view
    }
    private func setupUI(){
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        searchBar.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)

        callBuyListApi()
    }
    
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    private func callBuyListApi() {
        var requestParams = [String: Any]()
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["include_zero_balance_also"] = true
        requestParams["multi_coin_wallet_group_id"] = UserDefaultManager.shared.groupID
      //  SwiftLoader.show(vc: self)
        viewModel.callReceivedItemListApi(with: requestParams) { response in
            
            self.isLoading = false
            self.refreshControl.endRefreshing()
                self.view.setTemplateWithSubviews(false)
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let tokens = resultData.result?.balances {
                        self.arrTokens = tokens
                        self.tempArrayToken = tokens
                    }
                }
                   
                self.buyListTableview.reloadData()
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
            self.buyListTableview.reloadData()
        }
    }
    
}

extension BuyItemListingVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isLoading {
            return 5
        } else {
            return self.arrTokens?.count ?? 0
        }
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: CoinItemCell.self), for: indexPath) as! CoinItemCell
        cell.selectionStyle = .none
        if self.arrTokens != nil {
            cell.setupCellItem(model: self.arrTokens![indexPath.row])
        }
       
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
      
        if bISFromSendCoin {
            delegate?.updateSelectedItem(selectedItem: self.arrTokens![indexPath.row])
            self.dismiss(animated: true, completion: nil)
        } else {
            let buyCointVC = BuyEnterAmountVC.instantiate(fromAppStoryboard: .Wallet) as BuyEnterAmountVC
            buyCointVC.item = self.arrTokens![indexPath.row]
            buyCointVC.providerItem = ProviderItem(Name: "Transak", imageId: "transak", Detail: "Third Party Provider")
            buyCointVC.modalPresentationStyle = .overFullScreen
            self.present(buyCointVC, animated: true, completion: nil)
        }
    }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.setTemplateWithSubviews(isLoading, animate: true, viewBackgroundColor: .systemBackground)
    }

}


