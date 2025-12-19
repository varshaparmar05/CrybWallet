//
//  UIViewController + Extension.swift
//  Reltime
//
//  Created by Abhijith on 12/01/22.
//

import Foundation
import UIKit
import SwiftUI
extension UIViewController {
    func tokenExpiryToast(toastMessage:String,_ duration: CGFloat = 4,_ position: ToastType = .bottom) {
        
        let currentWindow: UIView = self.view
        let bgView = UIView(frame: currentWindow.bounds)
        bgView.backgroundColor = .clear
        bgView.tag = 555
        var yVal = CGFloat()
        switch position {
        case .top:
            yVal = 140
        case .bottom:
            yVal = (self.view.bounds.size.height) - 200
        case .middle:
            yVal = self.view.frame.height / 2
        }
        let lblMessage = UILabel()
        lblMessage.numberOfLines = 0
        lblMessage.lineBreakMode = .byWordWrapping
        lblMessage.textColor = .white
        lblMessage.backgroundColor = UIColor.gray
        lblMessage.textAlignment = .center
        lblMessage.font = UIFont.init(name: "karla-Regular", size: 15)
        lblMessage.text = toastMessage
        
        let maxSizeTitle : CGSize = CGSize(width: self.view.bounds.size.width-16, height: self.view.bounds.size.height)
        var expectedSizeTitle : CGSize = lblMessage.sizeThatFits(maxSizeTitle)
        expectedSizeTitle = CGSize(width: maxSizeTitle.width.getminimum(value2:expectedSizeTitle.width), height: maxSizeTitle.height.getminimum(value2:expectedSizeTitle.height))
        lblMessage.frame = CGRect(x:((self.view.bounds.size.width)/2) - ((expectedSizeTitle.width+16)/2) , y: yVal, width: expectedSizeTitle.width+16, height: expectedSizeTitle.height+16)
        lblMessage.layer.cornerRadius = 8
        lblMessage.layer.masksToBounds = true
        bgView.addSubview(lblMessage)
        currentWindow.addSubview(bgView)
        lblMessage.alpha = 0
        
        UIView.animateKeyframes(withDuration:TimeInterval(duration) , delay: 0, options: [] , animations: {
            lblMessage.alpha = 1
            
        }, completion: {sucess in
            UIView.animate(withDuration:TimeInterval(duration), delay: 10, options: [] , animations: {
                lblMessage.alpha = 0
                bgView.alpha = 0
                
            })
            bgView.removeFromSuperview()
        })
    }
    
    func showToast(toastMessage:String,_ duration: CGFloat = 3,_ position: ToastType = .middle) {
        
        let currentWindow: UIView = self.view
        let bgView = UIView(frame: currentWindow.bounds)
        bgView.backgroundColor = .clear
        bgView.tag = 555
        var yVal = CGFloat()
        switch position {
        case .top:
            yVal = 140
        case .bottom:
            yVal = (self.view.bounds.size.height) - 200
        case .middle:
            yVal = self.view.frame.height / 2
        }
        let lblMessage = UILabel()
        lblMessage.numberOfLines = 0
        lblMessage.lineBreakMode = .byWordWrapping
        lblMessage.textColor = .white
        lblMessage.backgroundColor = UIColor.lightGray
        lblMessage.textAlignment = .center
        lblMessage.font = UIFont.init(name: "Inter-Regular", size: 15)
        lblMessage.text = toastMessage
        
        let maxSizeTitle : CGSize = CGSize(width: self.view.bounds.size.width-16, height: self.view.bounds.size.height)
        var expectedSizeTitle : CGSize = lblMessage.sizeThatFits(maxSizeTitle)
        expectedSizeTitle = CGSize(width: maxSizeTitle.width.getminimum(value2:expectedSizeTitle.width), height: maxSizeTitle.height.getminimum(value2:expectedSizeTitle.height))
        lblMessage.frame = CGRect(x:((self.view.bounds.size.width)/2) - ((expectedSizeTitle.width+16)/2) , y: yVal, width: expectedSizeTitle.width+16, height: expectedSizeTitle.height+16)
        lblMessage.layer.cornerRadius = 8
        lblMessage.layer.masksToBounds = true
        bgView.addSubview(lblMessage)
        currentWindow.addSubview(bgView)
        lblMessage.alpha = 0
        
        UIView.animateKeyframes(withDuration:TimeInterval(duration) , delay: 0, options: [] , animations: {
            lblMessage.alpha = 1
            
        }, completion: {sucess in
            UIView.animate(withDuration:TimeInterval(duration), delay: 10, options: [] , animations: {
                lblMessage.alpha = 0
                bgView.alpha = 0
                
            })
            bgView.removeFromSuperview()
        })
    }
    func toolBar() -> UIToolbar{
        let toolBar = UIToolbar()
        toolBar.barStyle = .default
        toolBar.isTranslucent = true
        toolBar.barTintColor = UIColor.init(red: 0/255, green: 25/255, blue: 61/255, alpha: 1) //Write what you want for color
        let space = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let buttonTitle = "Done" //Or "Tamam"
        let cancelButtonTitle = "Cancel" //Or "İptal" for Turkish
        let doneButton = UIBarButtonItem(title: buttonTitle, style: .done, target: self, action: #selector(onClickDoneButton))
        let cancelButton = UIBarButtonItem(title: cancelButtonTitle, style: .plain, target: self, action: #selector(onClickCancelButton))
        doneButton.tintColor = .white
        cancelButton.tintColor = .white
        toolBar.setItems([cancelButton, space, doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        toolBar.sizeToFit()
        return toolBar
    }
    
    @objc func onClickDoneButton(){
        view.endEditing(true)
    }
    
    @objc func onClickCancelButton(){
        view.endEditing(true)
    }
    public func showAlertMessage(vc: UIViewController, titleStr:String, messageStr:String) -> Void {
        let alert = UIAlertController(title: titleStr, message: messageStr, preferredStyle: UIAlertController.Style.alert);
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "Default action"), style: .default, handler: { _ in
            //NSLog("The \"OK\" alert occured.")
        }))
        vc.present(alert, animated: true, completion: nil)
    }
    public func openAlertWithAction(title: String,
                                    message: String,
                                    alertStyle:UIAlertController.Style,
                                    actionTitles:[String],
                                    actionStyles:[UIAlertAction.Style],
                                    actions: [((UIAlertAction) -> Void)]){
        
        let alertController = UIAlertController(title: title, message: message, preferredStyle: alertStyle)
        for(index, indexTitle) in actionTitles.enumerated(){
            let action = UIAlertAction(title: indexTitle, style: actionStyles[index], handler: actions[index])
            alertController.addAction(action)
        }
        self.present(alertController, animated: true)
    }
    
    
        func presentAlert(title: String?, message: String? = nil, okHandler: (() -> Void)? = nil, cancelHandler: (() -> Void)? = nil) {
            let alert = UIAlertController(
                title: title,
                message: message,
                preferredStyle: .alert
            )
            
            alert.addAction(.init(title: "OK", style: .default, handler: { _ in
                okHandler?()
            }))
            
            if let cancelHandler = cancelHandler {
                alert.addAction(.init(title: "Cancel", style: .destructive, handler: { _ in
                    cancelHandler()
                }))
            }
            
            present(alert, animated: true, completion: nil)
        }
        
        func presentAlert(
            title: String?,
            message: String? = nil,
            textFieldPlaceholder: String? = nil,
            okHandler: @escaping ((String?) -> Void),
            cancelHandler: (() -> Void)? = nil
        ) {
            let alert = UIAlertController(
                title: title,
                message: message,
                preferredStyle: .alert
            )
            
            alert.addTextField { textField in
                textField.placeholder = textFieldPlaceholder
            }
            
            alert.addAction(.init(title: "OK", style: .default, handler: { _ in
                okHandler(alert.textFields?.first?.text)
            }))
            
            alert.addAction(.init(title: "Cancel", style: .destructive, handler: { _ in
                cancelHandler?()
            }))
            
            present(alert, animated: true, completion: nil)
        }
        
        func presentAlert(title: String?, message: String? = nil, actions: [UIAlertAction], cancelHandler: (() -> Void)? = nil) {
            let alert = UIAlertController(
                title: title,
                message: message,
                preferredStyle: .alert
            )
            
            actions.forEach { alert.addAction($0) }
            alert.addAction(.init(title: "Cancel", style: .destructive, handler: { _ in
                cancelHandler?()
            }))
            
            present(alert, animated: true, completion: nil)
        }
    
}

extension CGFloat {
    func getminimum(value2:CGFloat)->CGFloat {
        if self < value2 {
            return self
            
        } else {
            return value2
            
        }
    }
}

enum ToastType {
    case top
    case bottom
    case middle
}
