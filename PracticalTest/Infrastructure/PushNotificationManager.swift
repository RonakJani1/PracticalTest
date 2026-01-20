//
//  PushNotificationManager.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation
import UserNotifications
import AppKit
import Combine
#if canImport(FirebaseMessaging)
import FirebaseMessaging
#endif

@MainActor
final class PushNotificationManager: NSObject, ObservableObject {

    @Published private(set) var lastReceipt: PushReceipt?

    func requestPermissionAndRegister() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error { Logger.log("Notification permission error: \(error)", level: .error) }
            if granted {
                DispatchQueue.main.async { NSApplication.shared.registerForRemoteNotifications() }
            }
        }
    }

    func didReceiveRemoteNotification(userInfo: [AnyHashable: Any]) {
        let batchId = userInfo["batchId"] as? String
        lastReceipt = PushReceipt(receivedAt: Date(), batchId: batchId)
    }

    func didRegisterForRemoteNotifications(deviceToken: Data, userId: String) {
        #if canImport(FirebaseMessaging)
        Messaging.messaging().apnsToken = deviceToken
        Messaging.messaging().token { token, error in
            if let error { Logger.log("FCM token error: \(error)", level: .error); return }
            guard let token else { return }
            Task {
                try? await FirebaseService().saveDeviceToken(userId: userId, token: token)
            }
        }
        #else
        Logger.log("FirebaseMessaging not linked; cannot fetch FCM token.", level: .info)
        #endif
    }
}
