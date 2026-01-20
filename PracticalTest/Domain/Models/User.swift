//
//  User.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation

struct User: Identifiable, Codable, Equatable {
    let id: String
    let email: String
    let saltBase64: String
    let createdAt: TimeInterval
}
