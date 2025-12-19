//
//  ContactusVC.swift
//  Cryb
//
//  Created by kaushal panchal on 27/06/22.
//

import UIKit

class ContactusVC: UIViewController {
    var userstore :UserStore!
    @IBOutlet weak var subjectTextfield: UITextField!
    @IBOutlet weak var subjectContainerView: UIView!
    
    @IBOutlet weak var messageTextview: UITextView!
    @IBOutlet weak var messageContainerView: UIView!
    @IBOutlet weak var submitButton: UIButton!
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        messageTextview.placeholder = "Message*"
    }
    
    @IBAction func submitButtonTapped(_ sender: Any) {
        
        if subjectTextfield.text?.trimmingCharacters(in: .whitespacesAndNewlines).count ?? 0 == 0 {
            self.showAlertMessage(vc: self, titleStr: appName, messageStr: AppMessages.addSubject)
        } else if messageTextview.text?.trimmingCharacters(in: .whitespacesAndNewlines).count ?? 0 == 0 {
            self.showAlertMessage(vc: self, titleStr: appName, messageStr: AppMessages.addBody)
        } else {
            SwiftLoader.show(vc: self)
            userstore.requestSubmitContactUs(
                request: ContactUsRequest(name: "\(userstore.user?.firstName ?? "")\(userstore.user?.lastName ?? "")", from_email: (userstore.user?.email)!, subject: subjectTextfield.text ?? "", body: messageTextview.text),
                onError: { error in
                    SwiftLoader.hide()
                    self.showAlertMessage(vc: self, titleStr: appName, messageStr: error.errorDescription ?? "")
                },
                onSuccess: {
                    SwiftLoader.hide()
                }
            )
        }
    }
    
    override func viewDidLayoutSubviews() {
        self.navigationController?.isNavigationBarHidden = true
        DispatchQueue.main.async {
            self.addBorderGradient(to: self.subjectContainerView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight)
            self.addBorderGradientWithCornerRadius(to: self.messageContainerView, startColor: UIColor(red: 53.0/255.0, green: 195.0/255.0, blue: 222.0/255.0, alpha: 0.3), endColor: UIColor(red: 131.0/255.0, green: 15.0/255.0, blue: 253.0/255.0, alpha: 0.3), lineWidth: 2, startPoint: CGPoint.topLeft, endPoint: CGPoint.bottomRight, cornerRadius: 15.0)
        }
    }
    @IBAction func clickClose(_ sender: Any) {
        self.dismiss(animated: true)
    }
}

