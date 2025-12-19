//
//  PotfolioItemSelectedPopupVC.swift
//  Wallet
//
//  Created by kaushal panchal on 01/04/22.
//

import UIKit
import HDWalletKit
class PortfolioItemSelectedPopupVC: UIViewController {
    @IBOutlet weak var coinImageview    : UIImageView!
    @IBOutlet weak var coinName : UILabel!
    @IBOutlet weak var coinMoreOptionButton : UIButton!
    @IBOutlet weak var coinAmount : UILabel!
    @IBOutlet weak var coinValue : UILabel!
    @IBOutlet weak var coinNetworkName : UILabel!
    @IBOutlet weak var sendButton : UIButton!
    @IBOutlet weak var viewNoitem: UIView!
    var selectedCoin = TokenItem()
    let viewModel = TransactionListingViewModel()
    @IBOutlet weak var transactionsListTableview    : UITableView! {
        didSet {
            transactionsListTableview.register(UINib(nibName: "TransactionListCell", bundle: nil), forCellReuseIdentifier: "TransactionListCell")
            transactionsListTableview.register(UINib(nibName: "TransactionHeaderCell", bundle: nil), forCellReuseIdentifier: "TransactionHeaderCell")
            transactionsListTableview.estimatedRowHeight = 75
        }
    }
    
    let refreshControl = UIRefreshControl()
    var arrTokens = [Row]()
    var totalCount = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    func setupUI() {
        coinName.text = selectedCoin.name?.capitalized
        coinImageview.kf.setImage(with: URL(string: ApiManager.shared.getImageUrl(imageID: selectedCoin.imageId ?? 0)))
        coinValue.text =  "\(String(format: "%.4f", selectedCoin.tokenbalance ?? 0.0)) \(selectedCoin.token ?? "")"
        coinAmount.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "") \(String(format: "%.4f", selectedCoin.balance ?? 0))"
        coinNetworkName.text = selectedCoin.network
        if selectedCoin.balance ?? 0 > 0 {
            sendButton.alpha = 1.0
            sendButton.isUserInteractionEnabled = true
        } else {
            sendButton.alpha = 0.5
            sendButton.isUserInteractionEnabled = false
        }
        DispatchQueue.main.async {
            self.addPullToRefresh()
            self.addInfiniteScroll()
        }
        self.callTransactionListAPI()
    }
    
    deinit {
        transactionsListTableview.fty.clear()
    }
    //MARK:- Private api call---------------
    private func callTransactionListAPI(isPulltoRefresh : Bool = false) {
        var requestParams = [String: Any]()
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["network"] = selectedCoin.network
        requestParams["limit"] = 15
        requestParams["offset"] = isPulltoRefresh == true ? 0 : arrTokens.count
        requestParams["token"] = selectedCoin.token
        requestParams["wallet_group_id"] = UserDefaultManager.shared.groupID        
        SwiftLoader.show(vc: self)
        self.arrTokens.removeAll()
        viewModel.callTransactionItemListApi(with: requestParams) { [self] response in
            SwiftLoader.hide()
            refreshControl.endRefreshing()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    self.totalCount = resultData.result?.txns.count ?? 0
                    if let tokens = resultData.result?.txns.rows, tokens.count > 0 {
                        if isPulltoRefresh {
                            self.arrTokens = tokens
                        } else {
                            self.arrTokens.append(contentsOf: tokens)
                        }
                        self.transactionsListTableview.isHidden = false
                        self.viewNoitem.isHidden = true
                    } else {
                        self.transactionsListTableview.isHidden = self.arrTokens.count > 0 ? false : true
                        self.viewNoitem.isHidden = false
                    }
                    
                    self.transactionsListTableview.fty.pullToRefresh.end()
                    self.transactionsListTableview.fty.infiniteScroll.end()
                    if self.arrTokens.count < totalCount {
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
    @IBAction func clickMore(_ sender: Any) {
       
    }
    @IBAction func sentItemTapped(_ sender: Any) {
       
        let sendCointVC = SendCointVC.instantiate(fromAppStoryboard: .WalletPortfolio) as SendCointVC
        sendCointVC.selectedCoin = selectedCoin
        sendCointVC.modalPresentationStyle = .overFullScreen
        self.present(sendCointVC, animated: true, completion: nil)
    }
    @IBAction func buyItemTapped(_ sender: Any) {
        
        let buyCointVC = BuyEnterAmountVC.instantiate(fromAppStoryboard: .Wallet) as BuyEnterAmountVC
        buyCointVC.item = selectedCoin
        buyCointVC.providerItem = ProviderItem(Name: "Transak", imageId: "transak", Detail: "Third Party Provider")
        buyCointVC.modalPresentationStyle = .overFullScreen
        self.present(buyCointVC, animated: true, completion: nil)
        
    }
   
    @IBAction func recieveItemTapped(_ sender: Any) {
        let receiveCryptoVC = ReceiveCryptoVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        receiveCryptoVC.selectedCoin = selectedCoin
        self.presentPanModal(receiveCryptoVC)
    }
    
    @IBAction func moreTapped(_ sender: Any) {
        let transactionListVC = TransactionListVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        transactionListVC.modalPresentationStyle = .overFullScreen
        transactionListVC.selectedCoin = selectedCoin
        transactionListVC.isNFTHistory = false
        self.present(transactionListVC, animated: true, completion: nil)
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
                if self.arrTokens.count < self.totalCount {
                    self.callTransactionListAPI()
                }
            }
        }
        transactionsListTableview.fty.infiniteScroll.isEnabled = false
    }
}
extension PortfolioItemSelectedPopupVC: PanModalPresentable {

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .darkContent
    }

    var panScrollable: UIScrollView? {
        return nil
    }

    var longFormHeight: PanModalHeight {
        /*
         let totalheight = self.arrTokens.count * 30
         return .contentHeight(CGFloat(totalheight))
         */
        return .contentHeight(650)
    }
    
    var shortFormHeight: PanModalHeight {
        return .contentHeight(430)
    }

    var anchorModalToLongForm: Bool {
        return true
    }
}


extension PortfolioItemSelectedPopupVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arrTokens.count
    }
    
//    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
//        let headerView = Bundle.main.loadNibNamed("TransactionHeaderCell", owner: self, options: nil)?.first as? UIView
//        return headerView
//    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: TransactionListCell.self), for: indexPath) as! TransactionListCell
        let item  = self.arrTokens[indexPath.row]
        cell.setupCellItem(item: item)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 30
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item  = self.arrTokens[indexPath.row]
        if item.transactionType?.lowercased() == "Bought".lowercased()
        {
            let buytrasactionsDetailsVC = BuyTransactionDetailVC.instantiate(fromAppStoryboard: .Wallet)
            buytrasactionsDetailsVC.txnHash = self.arrTokens[indexPath.row].transactionHash ?? ""
            buytrasactionsDetailsVC.transactionId = self.arrTokens[indexPath.row].transactionId ?? ""
            buytrasactionsDetailsVC.modalPresentationStyle = .overFullScreen
            self.present(buytrasactionsDetailsVC, animated: true, completion: nil)
        } else {
            let trasactionsDetailsVC = TrasactionsDetailsVC.instantiate(fromAppStoryboard: .WalletPortfolio)
            trasactionsDetailsVC.txnHash = self.arrTokens[indexPath.row].transactionHash ?? ""
            trasactionsDetailsVC.transactionId = self.arrTokens[indexPath.row].transactionId ?? ""
            trasactionsDetailsVC.modalPresentationStyle = .overFullScreen
            self.present(trasactionsDetailsVC, animated: true, completion: nil)
        }    
    }
}
