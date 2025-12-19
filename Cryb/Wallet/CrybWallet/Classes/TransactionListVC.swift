//
//  TransactionListVC.swift
//  Wallet
//
//  Created by kaushal panchal on 14/04/22.
//

import UIKit

import UIKit
import Kingfisher



class TransactionListVC: UIViewController {
    //MARK:- Outlet Declaration-------------------------------------------------
    @IBOutlet weak var transactionsListTableview    : UITableView! {
        didSet {
            transactionsListTableview.register(UINib(nibName: "TransactionListCell", bundle: nil), forCellReuseIdentifier: "TransactionListCell")
            transactionsListTableview.register(UINib(nibName: "TransactionHeaderCell", bundle: nil), forCellReuseIdentifier: "TransactionHeaderCell")
            transactionsListTableview.estimatedRowHeight = 75
        }
    }
    private var isLoading = true {
         didSet {
             transactionsListTableview.isUserInteractionEnabled = !isLoading
             transactionsListTableview.reloadData()
         }
     }
    //MARK:-  Declaration-------------------------------------------------------

    let refreshControl = UIRefreshControl()
    var arrTokens : [Row]?
    var isNFTHistory:Bool!
    var selectedCoin = TokenItem()
    var selectedNFT = NFTItem()
    let viewModel = TransactionListingViewModel()
    var totalCount = 0
    //MARK:- Life Cycle---------------------------------------------------------

    override func viewDidLoad() {
        super.viewDidLoad()
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
           refreshControl.addTarget(self, action: #selector(self.refresh(_:)), for: .valueChanged)
        transactionsListTableview.addSubview(refreshControl)
        isLoading = true
        transactionsListTableview.setTemplateWithSubviews(true)
        // Do any additional setup after loading the view.
        setupUI()
    }
    //MARK:- Private Methods----------------------------------------------------
    @objc func refresh(_ sender: AnyObject) {
        
        self.callTransactionListAPI()
       // Code to refresh table view
    }
    //MARK :- Private methods------------------------------------------------------------------------------
    private func setupUI(){
        DispatchQueue.main.async {
            self.addPullToRefresh()
            self.addInfiniteScroll()
        }
        self.callTransactionListAPI()
    }
    
    deinit {
        transactionsListTableview.fty.clear()
    }
    
   //MARK:- Action method-------------------------------------------------------
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    //MARK:- API Call-----------------------------------------------------------
    private func callTransactionListAPI(isPulltoRefresh : Bool = false) {
        var requestParams = [String: Any]()
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["network"] = selectedCoin.network
        requestParams["limit"] = 15
        requestParams["offset"] = isPulltoRefresh == true ? 0 : arrTokens?.count
        requestParams["token"] = selectedCoin.token
        requestParams["wallet_group_id"] = UserDefaultManager.shared.groupID
        viewModel.callTransactionItemListApi(with: requestParams) { [self] response in
            SwiftLoader.hide()
            self.isLoading = false
            self.refreshControl.endRefreshing()
                self.view.setTemplateWithSubviews(false)
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    self.totalCount = resultData.result?.txns.count ?? 0
                    if let tokens = resultData.result?.txns.rows, tokens.count > 0 {
                        if isPulltoRefresh {
                            self.arrTokens = tokens
                        } else {
                            if self.arrTokens?.count ?? 0 > 0 {
                                self.arrTokens?.append(contentsOf: tokens)
                            } else {
                                self.arrTokens = tokens
                            }
                        }
                        self.transactionsListTableview.isHidden = false
                    } else {
                        self.transactionsListTableview.isHidden = self.arrTokens?.count ?? 0 > 0 ? false : true
                    }
                    
                    self.transactionsListTableview.fty.pullToRefresh.end()
                    self.transactionsListTableview.fty.infiniteScroll.end()
                    if self.arrTokens?.count ?? 0 < totalCount {
                        self.transactionsListTableview.fty.infiniteScroll.isEnabled = true
                    } else {
                        self.transactionsListTableview.fty.infiniteScroll.isEnabled = false
                    }
                }
                self.transactionsListTableview.reloadData()
                case .failure(let error):
                        self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                    break
                
            }
        }
    }
    // MARK: - Add PullToRefresh
    func addPullToRefresh() {
        let animator = DefaultRefreshAnimator(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
        animator.activityIndicatorView.color = UIColor(red: 86.0/255.0, green: 117.0/255.0, blue: 235.0/255.0, alpha: 1.0)
        addPullToRefreshWithAnimator(animator: animator)
    }
    func addPullToRefreshWithAnimator(animator: CustomPullToRefreshAnimator) {
        transactionsListTableview.fty.pullToRefresh.add(animator: animator) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [unowned self] in
                self.callTransactionListAPI(isPulltoRefresh: true)
            }
        }
    }
    // MARK: - Add InfiniteScroll
    func addInfiniteScroll() {
        let animator = DefaultInfiniteAnimator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
        animator.activityIndicatorView.color = UIColor(red: 86.0/255.0, green: 117.0/255.0, blue: 235.0/255.0, alpha: 1.0)
        addInfiniteScrollWithAnimator(animator: animator)
    }
    func addInfiniteScrollWithAnimator(animator: CustomInfiniteScrollAnimator) {
        transactionsListTableview.fty.infiniteScroll.add(animator: animator) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [unowned self] in
                if self.arrTokens?.count ?? 0 < self.totalCount {
                    self.callTransactionListAPI()
                }
            }            
        }
        transactionsListTableview.fty.infiniteScroll.isEnabled = false
    }
}

//MARK:- Transaction Table delegate-----------------------------------------------------------
extension TransactionListVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isLoading {
            return 5
        }else
        {
            return self.arrTokens?.count ?? 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: TransactionListCell.self), for: indexPath) as! TransactionListCell
        if self.arrTokens != nil {
        let item  = self.arrTokens![indexPath.row]
        cell.setupCellItem(item: item)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 30
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item  = self.arrTokens![indexPath.row]
        if item.transactionType?.lowercased() == "Bought".lowercased()
        {
            let buytrasactionsDetailsVC = BuyTransactionDetailVC.instantiate(fromAppStoryboard: .Wallet)
            buytrasactionsDetailsVC.txnHash = self.arrTokens![indexPath.row].transactionHash ?? ""
            buytrasactionsDetailsVC.transactionId = self.arrTokens![indexPath.row].transactionId ?? ""
            buytrasactionsDetailsVC.modalPresentationStyle = .overFullScreen
            self.present(buytrasactionsDetailsVC, animated: true, completion: nil)
        } else {
            
            if item.datas != nil {
                let trasactionsDetailsVC = NFTTransactionDetailVC.instantiate(fromAppStoryboard: .WalletPortfolio)
                trasactionsDetailsVC.txnHash = self.arrTokens![indexPath.row].transactionHash ?? ""
                trasactionsDetailsVC.transactionId = self.arrTokens![indexPath.row].transactionId ?? ""
                trasactionsDetailsVC.modalPresentationStyle = .overFullScreen
                self.present(trasactionsDetailsVC, animated: true, completion: nil)
                
            }else
            {
                let trasactionsDetailsVC = TrasactionsDetailsVC.instantiate(fromAppStoryboard: .WalletPortfolio)
                trasactionsDetailsVC.txnHash = self.arrTokens![indexPath.row].transactionHash ?? ""
                trasactionsDetailsVC.transactionId = self.arrTokens![indexPath.row].transactionId ?? ""
                trasactionsDetailsVC.modalPresentationStyle = .overFullScreen
                self.present(trasactionsDetailsVC, animated: true, completion: nil)
            }
            
          
        }
    }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.setTemplateWithSubviews(isLoading, animate: true, viewBackgroundColor: .systemBackground)
    }
}
