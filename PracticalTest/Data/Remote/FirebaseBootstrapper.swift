//
//  FirebaseBootstrapper.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//

import Foundation

#if canImport(FirebaseCore)
import FirebaseCore
#endif

enum FirebaseBootstrapper {
    static func configure() {
        #if canImport(FirebaseCore)
        let plistName = AppConfig.firebasePlistName
        guard let path = Bundle.main.path(forResource: plistName, ofType: "plist") else {
            fatalError("Missing Firebase plist: \(plistName).plist")
        }
        guard let options = FirebaseOptions(contentsOfFile: path) else {
            fatalError("Failed to read FirebaseOptions from \(path)")
        }
        FirebaseApp.configure(options: options)
        #else
        Logger.log("FirebaseCore not linked; add Firebase SPM packages to enable cloud sync.", level: .info)
        #endif
    }
}
