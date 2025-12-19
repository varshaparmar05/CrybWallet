//
//  BuyProviderListVC.swift
//  Wallet
//
//  Created by Varsha Parmar on 13/04/22.
//

import UIKit

protocol BuyProviderListVCVCProtocol {
    func updateSelectedItem(selectedItem :ProviderItem)}

class BuyProviderListVC: UIViewController {
    @IBOutlet weak var backgroundContentView    : UIView!
    var delegate:BuyProviderListVCVCProtocol?
    @IBOutlet weak var providerListTableview    : UITableView! {
        didSet {
            providerListTableview.register(UINib(nibName: "ProviderTableViewCell", bundle: nil), forCellReuseIdentifier: "ProviderTableViewCell")
            providerListTableview.estimatedRowHeight = 80
        }
    }
    var bISFromProviderCoin = false
    var ArrProvider = [ProviderItem]()
   

    override func viewDidLoad() {
        super.viewDidLoad()
      
        setupUI()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let item = ProviderItem(Name: "Transak", imageId: "transak", Detail: "Third Party Provider")
        // Do any additional setup after loading the view.
        ArrProvider.append(item)
        providerListTableview.reloadData()
        
     //   self.showAlertMessage(vc: self, titleStr: appName, messageStr: "COMING SOON")
    }

    private func setupUI(){
        gradient.frame = self.view.bounds
        self.view.layer.insertSublayer(gradient, at: 0)
        backgroundContentView.roundCorners([.topLeft,.topRight], radius: 20)
    //    callReceivedListApi()
    }
    
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
  
   
}

extension BuyProviderListVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return ArrProvider.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: ProviderTableViewCell.self), for: indexPath) as! ProviderTableViewCell
        cell.selectionStyle = .none
     //   cell.setupCellItem(model: self.arrTokens[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if bISFromProviderCoin {
            delegate?.updateSelectedItem(selectedItem: self.ArrProvider[indexPath.row])
            self.dismiss(animated: true, completion: nil)
        }
    }
}
