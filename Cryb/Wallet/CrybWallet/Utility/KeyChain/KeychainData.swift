//
//  Keychain.swift
//  Reltime
//
//  Created by Abhijith on 20/03/22.
//

import Foundation
import KeychainSwift

class KeychainData {
    static let shared = KeychainData()
    
    private init() {}
   
   
    
    var getPrivateSolanaKey: String! {
        let keychain = KeychainSwift()
        return keychain.get("solanaprivatekey")
    }
    
   
    var getETHPrivateKey: String! {
        let keychain = KeychainSwift()
        return keychain.get("ETHPrivateKey")
        
    }
    
    
    var getBTCPrivateKey: String! {
        let keychain = KeychainSwift()
        return keychain.get("BTCPrivateKey")
        
    }
    func setEthPrivateKey(key: String) {
        let keychain = KeychainSwift()
        keychain.set(key, forKey: "ETHPrivateKey")
    }
    
    func setPrivateSolanaKey(key: String) {
        let keychain = KeychainSwift()
        keychain.set(key, forKey: "solanaprivatekey")
    }
    
    func setPrivateBTCKey(key: String) {
        let keychain = KeychainSwift()
        keychain.set(key, forKey: "BTCPrivateKey")
    }
    
//    func login(userData: UserDetails) {
//        let keychain = KeychainSwift()
//        keychain.set(userData.public_key ?? "", forKey: "loginPublicKey")
//    }
    
    
    func setMultiWalletAddress(key: String)
    {
        let keychain = KeychainSwift()
       // let array : NSArray = ["one", "two"]
        
        var arrAlready = self.getMultiWalletKeys()
        arrAlready.append(key)
        var data = Data()
            do {
                data = try NSKeyedArchiver.archivedData(withRootObject: arrAlready, requiringSecureCoding: true)
                keychain.set(data, forKey: "loginMultiPublicKey")
            } catch {
                print("archivedData Error");
            }
    }
    
    
    func getMultiWalletKeys() -> [String]
    {  let keychain = KeychainSwift()
        var array = [String]()
        if let receivedData = keychain.getData("loginMultiPublicKey"){
           // let result = receivedData.to(type: Int.self)
            do {
                array = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSArray.self, from: receivedData) as! [String]
            } catch {
                print("unarchivedObject Error");
            }
        }
       
        return array
    }
   
    func logout() {
        let keychain = KeychainSwift()
        keychain.delete("loginPublicKey")
    }
}

