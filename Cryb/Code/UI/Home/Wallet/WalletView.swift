//
//  WalletView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 11/02/2022.
//

import Rswift
import SwiftUI

struct WalletView: View {
    @Binding var showNavigationBar: Bool
    var userstore: UserStore
  
    init(userstore:UserStore,showNavigationBar: Binding<Bool>) {
        _showNavigationBar = showNavigationBar
        self.userstore = userstore
    }
    //@State private var index: Int = 0
    var body: some View {
        
        WalletViewController(userid: userstore.user?.id,userstore:userstore).padding(.bottom,UserDefaultManager.shared.groupID.count > 0 ? 0 : 100)  .onAppear {
            showNavigationBar = true
        }
        .background(R.color.white.color)
        .onDisappear {
            showNavigationBar = true
            if Screen_id == 1 {
                self.showNavigationBar = true
            }
            else{
                self.showNavigationBar = false
            }
        }
     }
}

struct WalletViewController: UIViewControllerRepresentable {
    var userid:String!
    var userstore :UserStore!
    func makeUIViewController(context: Context) -> UIViewController {
        UserDefaultManager.shared.userID = userid
        let storyboard = UIStoryboard(name: StoryboardName.wallet, bundle: Bundle.main)
        if(UserDefaultManager.shared.groupID.count > 0 ) {
            print("Current group id = \(UserDefaultManager.shared.groupID)")
            let walletVC = storyboard.instantiateViewController(identifier: ControllerIdentifier.VCWallet) as WalletVC
            walletVC.userid = userid
            walletVC.userstore = userstore
            let WalletNavVC = UINavigationController(rootViewController: walletVC)
            return WalletNavVC
        } else {
            let createWalletVC = storyboard.instantiateViewController(identifier: ControllerIdentifier.VCCreateWallet) as CreateWalletVC
            createWalletVC.userid = userid
            createWalletVC.userstore = userstore
            let WalletNavVC = UINavigationController(rootViewController: createWalletVC)
            return WalletNavVC
        }
    }
    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
        print("controll is here ")
    }
}

struct BackgroundviewController: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) ->  UIViewController {
        
        let storyboard = UIStoryboard(name: StoryboardName.wallet, bundle: Bundle.main)
        let controller = storyboard.instantiateViewController(identifier: ControllerIdentifier.VCBackground)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
        print("controll is here ")
        
    }
}
