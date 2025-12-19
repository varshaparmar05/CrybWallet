//
//  WalletVC.swift
//  Wallet
//
//  Created by Varsha Parmar on 23/03/22.
//

import UIKit
import Alamofire
import CoreMIDI
import UIView_Shimmer
enum CrybNetwork: String {
    case erc = "ERC-20"
    case sol = "SOL-20"
    case bep = "BEP-20"
    case btc = "BTC"
    case poly = "POLY-20"
}

extension UILabel: ShimmeringViewProtocol { }
extension UIStackView: ShimmeringViewProtocol { }
//extension UIButton: ShimmeringViewProtocol { }
//extension UITextField: ShimmeringViewProtocol { }
class WalletVC: UIViewController {
    
    
    @IBOutlet weak var viewNoData: UIView!
    // MARK: - Declaration--------------------------------------------------------
    let viewModel = WalletViewModel()
    let exchangviewModel = CoinExchangeViewModel()
    @IBOutlet weak var lblbalance: UILabel!
    @IBOutlet weak var sendButton: UIButton!
    private var apiService = ApiManager.shared
    @IBOutlet weak var scrMain: UIScrollView!
    @IBOutlet weak var txtSearch             : UITextField!
    @IBOutlet weak var const_scrollviewHeight             : NSLayoutConstraint!
    let defaultHeight = 330.0
    
    @IBOutlet weak var lblCoin          : UILabel!
    @IBOutlet weak var coinSelector     : UILabel!
    
    @IBOutlet weak var lblNFT           : UILabel!
    @IBOutlet weak var NFTSelector      : UILabel!
    var userid:String!
    var userstore :UserStore!
    @IBOutlet weak var portfolioCollectionView    : UICollectionView! {
        didSet {
            portfolioCollectionView.register(UINib(nibName: "WalletCoinCollectionCell", bundle: .main), forCellWithReuseIdentifier: "WalletCoinCollectionCell")
            portfolioCollectionView.register(UINib(nibName: "NFTCell", bundle: .main), forCellWithReuseIdentifier: "NFTCell")
        }
    }
    private var isLoading = true {
        didSet {
            portfolioCollectionView.isUserInteractionEnabled = !isLoading
            portfolioCollectionView.reloadData()
        }
    }
    
    private var isCoinSelect = true {
        willSet {
            let unselectedColor = UIColor(red: 22.0/255.0, green: 28.0/255.0, blue: 38.0/255.0, alpha: 0.4)
            let selectedColor = UIColor(red: 22.0/255.0, green: 28.0/255.0, blue: 38.0/255.0, alpha: 1.0)
            if newValue == true {
                lblCoin.textColor = selectedColor
                lblNFT.textColor = unselectedColor
                coinSelector.isHidden = false
                NFTSelector.isHidden = true
                self.callCurrencyListApi()
            } else {
                lblCoin.textColor = unselectedColor
                lblNFT.textColor = selectedColor
                coinSelector.isHidden = true
                NFTSelector.isHidden = false
                self.callNFTAPI()
            }
        }
    }
    
    var ArrPortfolio: [TokenItem]?
    var arrayOfNFTItems: [NFTItem]?
    let refreshControl = UIRefreshControl()
    var NFTResultData = ResultData()
    let currencyViewModel = CurrencyViewModel()

    var GrpID = String()
    // MARK: - Life Cycle------------------------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
        // SwiftLoader.show(vc: self)
        self.viewNoData.isHidden = true
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(self.refresh(_:)), for: .valueChanged)
        scrMain.addSubview(refreshControl) // not required when using UITableV
        print("print groupid = \(GrpID)")
        txtSearch.attributedPlaceholder = NSAttributedString(
            string: "Search Cryptos..",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.black]
        )
        isLoading = true
        isCoinSelect = true
        portfolioCollectionView.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
        exchangviewModel.CallExchange()
        view.setTemplateWithSubviews(true, viewBackgroundColor: .systemBackground)
        portfolioCollectionView.setTemplateWithSubviews(true)
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Screen_id = 1
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if let obj = object as? UICollectionView {
            if obj == self.portfolioCollectionView && keyPath == "contentSize" {
                if let newSize = change?[NSKeyValueChangeKey.newKey] as? CGSize {
                    const_scrollviewHeight.constant = newSize.height == 0 ? (defaultHeight + 300.0) : (newSize.height + defaultHeight)
                }
            }
        }
    }
    deinit {
        if self.portfolioCollectionView != nil
        {
            self.portfolioCollectionView.removeObserver(self, forKeyPath: "contentSize")
        }
        
    }
    // MARK: - Functions----------------------------------------------------
    @objc func refresh(_ sender: AnyObject) {
        self.callCurrencyListApi()
    }
    
    
    // MARK: - Action methods--------
    @IBAction func coinNFTToggleTapped(_ sender: UIButton) {
        isCoinSelect = sender.tag == 101 ? true : false
        self.portfolioCollectionView.reloadData()
    }
    
    @IBAction func searchActiveItemTapped(_ sender: Any) {
        let receiveItemVc = SearchActiveVC.instantiate(fromAppStoryboard: .Wallet)
        receiveItemVc.modalPresentationStyle = .overFullScreen
        self.present(receiveItemVc, animated: true, completion: nil)
    }
    @IBAction func sentItemTapped(_ sender: Any) {
        let sentItemVc = SentItemListingVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        sentItemVc.modalPresentationStyle = .overFullScreen
        self.present(sentItemVc, animated: true, completion: nil)
    }
    @IBAction func buyItemTapped(_ sender: Any) {
        let sentItemVc = BuyItemListingVC.instantiate(fromAppStoryboard: .Wallet)
        sentItemVc.modalPresentationStyle = .overFullScreen
        self.present(sentItemVc, animated: true, completion: nil)
    }
    @IBAction func buyCryptoItemTapped(_ sender: Any) {
        let sentItemVc = BuyItemListingVC.instantiate(fromAppStoryboard: .Wallet)
        sentItemVc.modalPresentationStyle = .overFullScreen
        self.present(sentItemVc, animated: true, completion: nil)
    }
    @IBAction func recieveItemTapped(_ sender: Any) {
        let receiveItemVc = ReceiveItemListingVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        receiveItemVc.modalPresentationStyle = .overFullScreen
        self.present(receiveItemVc, animated: true, completion: nil)
    }
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func clickSetting(_ sender: Any) {
        let settingsVC = SettingsVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        settingsVC.delegate = self
        settingsVC.userstore = userstore
        self.navigationController?.pushViewController(settingsVC, animated: true)
    }
    /*
     // MARK: - Navigation
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */
    private func callCurrencyListApi() {
        SwiftLoader.show(vc: self)
        currencyViewModel.callCurrencyAPI() { response in
            SwiftLoader.hide()
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let currency = resultData.result?.currency, let selectedCurrency =  self.userstore.user?.selected_currency {
                        let filteredCurrency = currency.filter({ $0.currencyKey == selectedCurrency })
                        if filteredCurrency.count > 0 {
                            UserDefaultManager.shared.defaultCurrency = filteredCurrency.first
                        }
                    }
                }
                if self.isCoinSelect {
                    self.callPortfolioAPI()
                } else{
                    self.callNFTAPI()
                }
            case .failure(let error):
                self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                break
            }
        }
    }
    private func callPortfolioAPI() {
        var requestParams = [String: Any]()
        requestParams["multi_coin_wallet_group_id"] = UserDefaultManager.shared.groupID
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        requestParams["include_zero_balance_also"] = true
        SwiftLoader.show(vc: self)
        viewModel.callPortfolioListApi(with: requestParams) { [self] response in
            SwiftLoader.hide()
            refreshControl.endRefreshing()
            self.isLoading = false
            view.setTemplateWithSubviews(false)
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let tokens = resultData.result?.balances, tokens.count > 0 {
                        self.ArrPortfolio = tokens
                        let sumWalletBalance = self.ArrPortfolio!.reduce(0, {$0 + $1.balance!}) //1000
                        lblbalance.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "")\(String(format: "%.4f", sumWalletBalance))"
                        sendButton.alpha = 1.0
                        sendButton.isUserInteractionEnabled = true
                        portfolioCollectionView.isHidden = false
                        viewNoData.isHidden = true
                    } else {
                        lblbalance.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "")0.0"
                        sendButton.alpha = 0.5
                        sendButton.isUserInteractionEnabled = false
                        portfolioCollectionView.isHidden = true
                        viewNoData.isHidden = false
                    }
                }
                
                self.portfolioCollectionView.reloadData()
                
            case .failure(let error):
                
                portfolioCollectionView.isHidden = true
                viewNoData.isHidden = false
                lblbalance.text = "\(UserDefaultManager.shared.defaultCurrency?.currencySymbol ?? "")0.0"
                self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                break
                
            }
        }
    }
    
    private func callNFTAPI() {
        var requestParams = [String: Any]()
        //"ba1b0cd7-187d-4e61-bcb5-ace5ceb35387"
        requestParams["multi_coin_wallet_group_id"] = UserDefaultManager.shared.groupID
        if let currencyKey = UserDefaultManager.shared.defaultCurrency?.currencyKey {
            requestParams["currency"] = currencyKey
        }
        SwiftLoader.show(vc: self)
        viewModel.callNFTListApi(with: requestParams) { [self] response in
            SwiftLoader.hide()
            refreshControl.endRefreshing()
            self.isLoading = false
            view.setTemplateWithSubviews(false)
            switch response {
                
            case .success(let resultData):
                if resultData.success == true {
                    if let resultDataObj = resultData.result {
                        self.NFTResultData = resultDataObj
                        if let nftItems = resultDataObj.nfts?.result, nftItems.count > 0 {
                            self.arrayOfNFTItems = nftItems
                            portfolioCollectionView.isHidden = false
                            viewNoData.isHidden = true
                        } else {
                            portfolioCollectionView.isHidden = true
                            viewNoData.isHidden = false
                        }
                    } else {
                        portfolioCollectionView.isHidden = true
                        viewNoData.isHidden = false
                    }
                }
                self.portfolioCollectionView.reloadData()
                
            case .failure(let error):
                  // self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
            
                portfolioCollectionView.isHidden = true
                viewNoData.isHidden = false
                break
                
            }
        }
    }
    
}

//MARK:- Portfolio Table Delegate--------------------- ---------------------------------
extension WalletVC: UICollectionViewDataSource, UICollectionViewDelegate,UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if isLoading {
            return 5
        }
        return isCoinSelect ? self.ArrPortfolio?.count ?? 0 : self.arrayOfNFTItems?.count ?? 0
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if isCoinSelect {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: String(describing: WalletCoinCollectionCell.self), for: indexPath) as! WalletCoinCollectionCell
            if let token = self.ArrPortfolio?[indexPath.row]{
                cell.setupCellItem(model: token)
            }
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: String(describing: NFTCell.self), for: indexPath) as! NFTCell
            if let NFTItem = self.arrayOfNFTItems?[indexPath.row] {
                cell.setupCellItem(model: NFTItem)
            }
            return cell
        }
        
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if isCoinSelect {
            let portfolioPopup = PortfolioItemSelectedPopupVC.instantiate(fromAppStoryboard: .WalletPortfolio) as PortfolioItemSelectedPopupVC
            if let token = self.ArrPortfolio?[indexPath.row]{
                portfolioPopup.selectedCoin = token
            }
            self.presentPanModal(portfolioPopup)
        } else {
            let nftDetailScreen = NFTDetailScreenVC.instantiate(fromAppStoryboard: .WalletPortfolio) as NFTDetailScreenVC
            if let nftItem = self.arrayOfNFTItems?[indexPath.row] {
                nftDetailScreen.selectedNFT = nftItem
                nftDetailScreen.strExplorerUrl  = "\(self.NFTResultData.nfts?.explorerUrl ?? "")/address/\(nftItem.tokenAddress ?? "")"
            }
            self.presentPanModal(nftDetailScreen)
        }
    }
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        cell.setTemplateWithSubviews(isLoading, animate: true, viewBackgroundColor: .systemBackground)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if isCoinSelect {
            return CGSize(width: UIScreen.main.bounds.size.width, height: 70.0)
        } else {
            return CGSize(width: (UIScreen.main.bounds.size.width - 40) / 2.1 , height: 281.0)
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        if isCoinSelect {
            return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        } else {
            return UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        }
    }
}

extension WalletVC : SettingsVCProtocol {
    func refreshWalletview() {
        self.refresh(refreshControl)
    }
}
