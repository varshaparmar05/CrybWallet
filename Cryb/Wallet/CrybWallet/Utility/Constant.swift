//
//  Constant.swift
//  H-Baby
//
//  Created by Kalyan Thakur on 01/09/20.
//  Copyright © 2020 Hiteshi Infotech. All rights reserved.
//

import UIKit

let appName = "Cryb"
let deviceType = "IOS"
let platformVersion = UIDevice.current.systemVersion
let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""

struct GlobalConstant {
    
   
    // MARK: APP Name and Url
    static var sensorInex = 0
    static let APP_NAME = ""
    static let Default_Image_URL = "http:.com:3010/"
    static let APIKey = ""
    static var sensorImage = ""
    static var sensorName = ""
    static let GoogleAPIKey = ""
    static let FACEBOOKSCHEME = ""
    static let KKLogin = ""
    // MARK: - Screen Size
    static let SCREENWIDTH = UIScreen.main.bounds.size.width
    static let SCREENHEIGHT = UIScreen.main.bounds.size.height
    static let SCREENMAXLENGTH = max(GlobalConstant.SCREENWIDTH, GlobalConstant.SCREENHEIGHT)
    static let SCREENMINLENGTH = min(GlobalConstant.SCREENWIDTH, GlobalConstant.SCREENHEIGHT)
    // MARK: - Device iPhone
    static let ISIPHONE4ORLESS  = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH < 568.0
    static let ISIPHONE5 = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 568.0
    static let ISIPHONE6 = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 667.0
    static let ISIPHONE6P = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 736.0
    static let ISIPHONEXAndXS = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 812.0
    static let ISIPHONEXSMax = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 2688.0
    static let ISIPHONEXR = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 1792.0
    static let ISIPAD = UIDevice.current.userInterfaceIdiom == .pad && GlobalConstant.SCREENMAXLENGTH == 1024.0
    static let ISIPADPRO = UIDevice.current.userInterfaceIdiom == .pad && GlobalConstant.SCREENMAXLENGTH == 1366.0
    // MARK: - Device Version
    static let SYSVERSIONFLOAT = (UIDevice.current.systemVersion as NSString).floatValue
    static let iOS7 = (GlobalConstant.SYSVERSIONFLOAT < 8.0 && GlobalConstant.SYSVERSIONFLOAT >= 7.0)
    static let iOS8 = (GlobalConstant.SYSVERSIONFLOAT >= 8.0 && GlobalConstant.SYSVERSIONFLOAT < 9.0)
    static let iOS9 = (GlobalConstant.SYSVERSIONFLOAT >= 9.0 && GlobalConstant.SYSVERSIONFLOAT < 10.0)
    // MARK: Navigation bar color
    static var font = UIFont(name:"Roboto-Regular", size: 13.0)
    static var fontMedium = UIFont(name:"Roboto-Medium", size: 13.0)
    
    static var fromDate: String!
    static var toDate: String!
    
    
    
}
    // MARK: All Storyboards
let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)


    // MARK: API Names

struct DeviceType {
   
    static let IS_IPHONE_5          = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 568.0
    static let IS_IPHONE_6          = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 667.0
    static let IS_IPHONE_6P         = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 736.0
    static let IS_IPHONE_X          = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 812
    static let IS_IPAD              = UIDevice.current.userInterfaceIdiom == .pad && GlobalConstant.SCREENMAXLENGTH  == 1024.0
    static let IS_IPAD_PRO          = UIDevice.current.userInterfaceIdiom == .pad && GlobalConstant.SCREENMAXLENGTH   == 1366.0
    static let IS_IPHONE_XSMAX      = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 896
    static let IS_IPHONE_XR         = UIDevice.current.userInterfaceIdiom == .phone && GlobalConstant.SCREENMAXLENGTH == 1792
}
struct AppMessages {
    
    static var termValidation = "Please Agree to Acknowledgement"
    static var walletCreated = "Wallet has been created successfully"
    static var walletImported = "Wallet has been Imported successfully"
    static var inCorrectMnemonic = "Incorrect mnemonic"
    static var inMnemonicValidation = "Please enter the mnemonic words separated by comma"
    static var inMnemonicValidationforRecovery = "Please select mnemonic words"
    static var addSubject = "Please enter subject"
    static var addBody = "Please enter your message"

    //Please enter the mnemonic words separated by comma
    
    
    struct AlertActiontitle{
        static var ok = "OK"

    }
}


struct UserDefaultKeys {
    static var authToken = "authenticationToken"
 
    
}

struct ControllerIdentifier
{
    static var VCWallet = "WalletVC"
    static var VCBackupWallet = "BackupWalletVC"
    static var VCRecoveryWallet = "RecoveryPhaseWallet"
    static var VCImportWallet = "ImportWalletVC"
    static var VCCreateWallet = "CreateWalletVC"
    static var VCBackground = "ViewForBackground"
    
    
    
}


struct StoryboardName{
    static var wallet = "Wallet"
    
}
