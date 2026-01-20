//
//  AppDelegate.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation
import AppKit
import FirebaseCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    var pushManager: PushNotificationManager?
    var currentUserIdProvider: (() -> String?)?

    func application(_ application: NSApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        guard let userId = currentUserIdProvider?() else { return }
        pushManager?.didRegisterForRemoteNotifications(deviceToken: deviceToken, userId: userId)
    }

    func application(_ application: NSApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        Logger.log("Remote notification registration failed: \(error)", level: .error)
    }

    func application(_ application: NSApplication, didReceiveRemoteNotification userInfo: [String : Any]) {
        pushManager?.didReceiveRemoteNotification(userInfo: userInfo)
    }
    
    func applicationDidFinishLaunching(_ notification: Notification) {
           FirebaseApp.configure()
       }
}
