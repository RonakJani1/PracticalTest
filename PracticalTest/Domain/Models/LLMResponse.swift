//
//  LLMResponse.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//



import Foundation
import Combine
import SwiftUI

struct LLMResponse: Identifiable, Equatable, Codable {
    let id: String
    let userId: String
    let prompt: String
    let responseText: String
    let createdAt: TimeInterval
}
