//
//  UserNotificationController.swift
//  Cryb
//
//  Created by Parth Mangi on 27/06/22.
//

import UserNotifications
import UIKit

class UserNotificationController : NSObject,UNUserNotificationCenterDelegate {
    
    let navigationController: UINavigationController

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
        super.init()
    }
    
    // you can add this to your `UNUserNotificationCenterDelegate` delegate
    // and show a banner notification when a push message is received
    func userNotificationCenter(_ center: UNUserNotificationCenter,
             willPresent notification: UNNotification,
             withCompletionHandler completionHandler:
                @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner])
    }
}
