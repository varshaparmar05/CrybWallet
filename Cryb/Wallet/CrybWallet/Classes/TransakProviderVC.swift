//
//  TransakProviderVC.swift
//  CrybWallet
//
//  Created by kaushal panchal on 19/04/22.
//

import UIKit

import UIKit
import WebKit
protocol TransakProviderVCProtocol {
    func transactionSuccess(status: Bool)
}
class TransakProviderVC: UIViewController, WKUIDelegate, WKNavigationDelegate {
    var delegate:TransakProviderVCProtocol?
    @IBOutlet var webView: WKWebView!
    var tokenId = String()
    var amountInDoller = Float()
    var tokenAddress = String()
    var network = String()
    var currency = String()
    var isSuccess = false
    override func loadView() {
        let webConfiguration = WKWebViewConfiguration()
        webView = WKWebView(frame: .zero, configuration: webConfiguration)
        webView.uiDelegate = self
        webView.navigationDelegate = self
        view = webView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "staging-global.transak.com"
        switch network.lowercased() {
        case "ERC-20".lowercased():
            network = "ethereum"
//            currency = "USD"
            break
        case "BEP-20".lowercased():
            network = "BSC"
//            currency = "USD"
            break
        case "POLY-20".lowercased():
            network = "POLYGON"
//            currency = "USD"
            break
        case "SOL-20".lowercased():
            network = "SOLANA"
//            currency = "EUR"
            break
        default:
            break
        }
        currency = UserDefaultManager.shared.defaultCurrency?.currencyKey ?? ""
        let myURL = URL(string: "\(ApiManager.shared.transakUrl?.url ?? "")/?apiKey=\(ApiManager.shared.transakAPIKey?.apiKey ?? "")&cryptoCurrencyCode=\(tokenId)&hideMenu=true&&fiatCurrency=\(currency.uppercased())&defaultCryptoCurrency=\(currency.uppercased())&network=\(network)&fiatAmount=\(amountInDoller.roundToDecimal(5))&hideExchangeScreen=false&walletAddress=\(tokenAddress)&exchangeScreenTitle=%20&isAutoFillUserData=true&redirectURL=http://www.reliableGroup.com")
        let myRequest = URLRequest(url: myURL!)
        webView.load(myRequest)
        
        let cancelItem =  UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(closeButtonTap))
        self.navigationItem.leftBarButtonItem = cancelItem
    }
    
    @objc func closeButtonTap(){
        self.dismiss(animated: true, completion: nil)
    }
    func webView(_ webView: WKWebView, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        if let serverTrust = challenge.protectionSpace.serverTrust {
            completionHandler(.useCredential, URLCredential(trust: serverTrust))
        }
    }
    func webView(_ webView: WKWebView, didReceiveServerRedirectForProvisionalNavigation navigation: WKNavigation!) {
        if let url = webView.url?.absoluteString{
            print("url = \(url)")
        }
    }
    public func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Swift.Void) {
        if let queryparams = navigationAction.request.url?.queryParameters,navigationAction.navigationType == .other && navigationAction.request.url?.host == "www.reliablegroup.com" {
            switch queryparams["status"]?.uppercased() {
            case "COMPLETED","PROCESSING":
                self.isSuccess = true
                break
            case "FAILED":
                self.isSuccess = false
                break
            default:
                break
            }
            self.perform(#selector(dismissView), with: queryparams, afterDelay: 1)
            decisionHandler(.cancel)
            return
            
        }
        decisionHandler(.allow)
    }
    @objc public func dismissView(){
        self.dismiss(animated: true, completion: nil)
        self.delegate?.transactionSuccess(status: self.isSuccess)
    }
}
