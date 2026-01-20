//
//  PasswordHasher.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation
import Security
import CryptoKit

enum PasswordHasher {
    static func makeSalt() -> String {
        var bytes = [UInt8](repeating: 0, count: 16)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return Data(bytes).base64EncodedString()
    }

    static func hash(password: String, saltBase64: String) -> String {
        let salt = Data(base64Encoded: saltBase64) ?? Data()
        let input = salt + Data(password.utf8)
        let digest = SHA256.hash(data: input)
        return Data(digest).base64EncodedString()
    }
}

