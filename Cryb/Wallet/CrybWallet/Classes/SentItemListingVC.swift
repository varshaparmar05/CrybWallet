//
//  SentItemListingVC.swift
//  Wallet
//
//  Created by kaushal panchal on 31/03/22.
//

import UIKit
import Kingfisher
import UIView_Shimmer

protocol SentItemListingVCProtocol {
    func updateSelectedItem(selectedItem :TokenItem)
}
class SentItemListingVC: UIViewController {
    var delegate:SentItemListingVCProtocol?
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
    @IBOutlet weak var sentItemListTableview    : UITableView! {
        didSet {
            sentItemListTableview.register(UINib(nibName: "CoinItemCell", bundle: nil), forCellReuseIdentifier: "CoinItemCell")
            sentItemListTableview.estimatedRowHeight = 75
        }
    }
    var tempArrayToken = [TokenItem]()
    let refreshControl = UIRefreshControl()
    var bISFromSendCoin = false
    var arrTokens : [TokenItem]?
    private var isLoading = true {
         didSet {
             sentItemListTableview.isUserInteractionEnabled = !isLoading
             sentItemListTableview.reloadData()
         }
     }
    
    let viewModel = ReceiveListingViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
        isLoading = true
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
           refreshControl.addTarget(self, action: #selector(self.refresh(_:)), for: .valueChanged)
        sentItemListTableview.addSubview(refreshControl)
        // Do any additional setup after loading the view.
        setupUI()
    }
    
    private func setupUI(){
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        searchBar.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        callSentListApi()
    }
    @objc func textFieldDidChange(_ textField: UITextField) {
        if self.tempArrayToken.count > 0 {
            self.arrTokens = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines).count ?? 0 > 0 ? self.tempArrayToken.filter {
                return $0.tokenApiId?.range(of: textField.text ?? "", options: .caseInsensitive) != nil || $0.token?.range(of: textField.text ?? "", options: .caseInsensitive) != nil || $0.name?.range(of: textField.text ?? "", options: .caseInsensitive) != nil
            } : self.tempArrayToken
            self.sentItemListTableview.reloadData()
        }
    }
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @objc func refresh(_ sender: AnyObject) {
        self.callSentListApi()
       // Code to refresh table view
    }
    private func callSentListApi() {
        var requestParams = [String: Any]()
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["include_zero_balance_also"] = false
        requestParams["multi_coin_wallet_group_id"] = UserDefaultManager.shared.groupID
       
        viewModel.callReceivedItemListApi(with: requestParams) { [self] response in
            self.isLoading = false
            self.refreshControl.endRefreshing()
                self.view.setTemplateWithSubviews(false)
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let tokens = resultData.result?.balances, tokens.count > 0 {
                        self.arrTokens = tokens
                        self.tempArrayToken = tokens
                        self.sentItemListTableview.isHidden = false
                    } else {
                        self.sentItemListTableview.isHidden = true
                    }
                }
                 
                self.sentItemListTableview.reloadData()
                case .failure(let error):
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                    break
                
            }
        }
    }
}

extension SentItemListingVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {

        if isLoading {
            return 5
        }else
        {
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
            let sendCointVC = SendCointVC.instantiate(fromAppStoryboard: .WalletPortfolio) as SendCointVC
            sendCointVC.selectedCoin = self.arrTokens![indexPath.row]
            sendCointVC.modalPresentationStyle = .overFullScreen
            self.present(sendCointVC, animated: true, completion: nil)
        }
        
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.setTemplateWithSubviews(isLoading, animate: true, viewBackgroundColor: .systemBackground)
    }

}
