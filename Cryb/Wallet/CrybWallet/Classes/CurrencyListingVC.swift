//
//  CurrencyListingVC.swift
//  Cryb
//
//  Created by kaushal panchal on 29/06/22.
//

import UIKit
import UIView_Shimmer
struct CurrencyItem: Codable {
    var currencyName = ""
    var currencyKey = ""
    var currencySymbol = ""
    var isSelected : Bool?
}

class CurrencyListingVC: UIViewController {
    @IBOutlet weak var backgroundContentView    : UIView!
    @IBOutlet weak var currencyListTableview    : UITableView! {
        didSet {
            currencyListTableview.register(UINib(nibName: "CurrencyItemCell", bundle: nil), forCellReuseIdentifier: "CurrencyItemCell")
            currencyListTableview.estimatedRowHeight = 75
        }
    }
    private var isLoading = true {
        didSet {
            currencyListTableview.isUserInteractionEnabled = !isLoading
            currencyListTableview.reloadData()
        }
    }
    var arrCurrencies : [CurrencyItem]?
    let viewModel = CurrencyViewModel()
    let refreshControl = UIRefreshControl()
    var userstore :UserStore!
    override func viewDidLoad() {
        super.viewDidLoad()
        isLoading = true
        currencyListTableview.setTemplateWithSubviews(true)
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(self.refresh(_:)), for: .valueChanged)
        currencyListTableview.addSubview(refreshControl) // not required
        // Do any additional setup after loading the view.
        setupUI()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    @objc func refresh(_ sender: AnyObject) {
        self.callCurrencyListApi()
        // Code to refresh table view
    }
    private func setupUI(){
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
        callCurrencyListApi()
    }
    
    @IBAction func clickClose(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    private func callCurrencyListApi() {
        viewModel.callCurrencyAPI() { response in
            
            self.isLoading = false
            self.refreshControl.endRefreshing()
            self.view.setTemplateWithSubviews(false)
            switch response {
            case .success(let resultData):
                if resultData.success == true {
                    if let currency = resultData.result?.currency {
                        self.arrCurrencies = currency.map{
                            var currencyItem = $0
                            if $0.currencyKey == UserDefaultManager.shared.defaultCurrency?.currencyKey {
                                currencyItem.isSelected = true
                            } else {
                                currencyItem.isSelected = false
                            }
                            return currencyItem
                        }
                    }
                }
                
                self.currencyListTableview.reloadData()
            case .failure(let error):
                self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.localizedDescription)
                break
                
            }
        }
    }
}

extension CurrencyListingVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isLoading {
            return 5
        } else {
            return self.arrCurrencies?.count ?? 0
        }
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: CurrencyItemCell.self), for: indexPath) as! CurrencyItemCell
        cell.selectionStyle = .none
        if let currencyItem = self.arrCurrencies?[indexPath.row] {
            cell.setupCellItem(model: currencyItem)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let currencyItem = self.arrCurrencies?[indexPath.row] {
            SwiftLoader.show(vc: self)
            userstore.requestSaveCurrency(
                request: SaveCurrencyRequest(user_id: userstore.user?.id ?? "", selected_currency: currencyItem.currencyKey),
                onError: { error in
                    SwiftLoader.hide()
                    print(error.toSaveCurrencyError())
                },
                onSuccess: {
                    SwiftLoader.hide()
                    self.userstore.user?.selected_currency = currencyItem.currencyKey
                    UserDefaultManager.shared.defaultCurrency = currencyItem
                    self.navigationController?.popViewController(animated: true)
                }
            )
        }
    }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.setTemplateWithSubviews(isLoading, animate: true, viewBackgroundColor: .systemBackground)
    }
}
